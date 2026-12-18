import { prisma } from "../..";
import { AuditService } from "../auditService";
import {
    type GetAllInterviewOutput,
    type GetFormOptionsInterviewOutput,
    type CreateInterviewInput,
    type UpdateInterviewInput,
    type InterviewAnswerInput
} from "@sirai/shared-types";

type TransactionClient = Parameters<Parameters<typeof prisma.$transaction>[0]>[0];

export class InterviewService {
    private auditService = new AuditService();
    private formId = 'entrevista';
    private tableName = 'tutorInterview';

    async getAll(requesterId: string): Promise<GetAllInterviewOutput[]> {
        const interviews = await prisma.tutorInterview.findMany({
            select: {
                id: true,
                assignee: { select: { id: true, name: true } },
                tutorId: true,
                tutor: {
                    select: {
                        id: true,
                        name: true,
                        liveAnimal: { select: { code: true }, orderBy: { code: 'asc' } }
                    }
                },
                date: true,
                notes: true,
                tutorAnswer: {
                    select: {
                        tutorQuestionId: true,
                        tutorQuestion: { select: { text: true } },
                        text: true,
                        quantity: true,
                        selectedOptions: {
                            select: { tutorAnswerOption: { select: { id: true, text: true } } },
                            orderBy: { tutorAnswerOptionId: 'asc' }
                        }
                    },
                    orderBy: { tutorQuestionId: 'asc' }
                }
            },
            orderBy: { date: 'desc' }
        });

        const interviewIds = interviews.map(i => i.id);

        const createLogs = await prisma.changeLog.findMany({
            where: {
                table: this.tableName,
                recordId: { in: interviewIds.map(String) },
                action: 'CREATE'
            },
            select: {
                recordId: true,
                auditLog: { select: { userId: true } }
            }
        });

        const creatorMap = new Map<string, string>();
        for (const log of createLogs) {
            creatorMap.set(log.recordId, log.auditLog.userId);
        }

        const interviewsWithPermission = await Promise.all(
            interviews.map(async (i) => {
                const permission = await this.auditService.canUserEditRecord(requesterId, this.tableName, String(i.id), this.formId);

                // Opções marcadas e texto livre em uma única linha
                function formatAnswer(answer: { text: string | null; quantity: number | null; selectedOptions: { tutorAnswerOption: { text: string } }[] }): string {
                    const parts = answer.selectedOptions.map(so => so.tutorAnswerOption.text);
                    if (answer.text) parts.push(answer.text);
                    if (parts.length === 0 && answer.quantity !== null && answer.quantity !== undefined) parts.push(String(answer.quantity));
                    return parts.join('; ');
                }

                const tutorAnswers = i.tutorAnswer.map(a => ({
                    questionId: a.tutorQuestionId,
                    questionText: a.tutorQuestion.text,
                    answerText: formatAnswer(a),
                    answerOptionIds: a.selectedOptions.map(so => so.tutorAnswerOption.id),
                    text: a.text ?? undefined
                }));

                return {
                    id: i.id,
                    canEdit: permission.canEdit,
                    createdByMe: creatorMap.get(String(i.id)) === requesterId,
                    tutorId: i.tutorId,
                    tutorName: i.tutor.name,
                    assigneeId: i.assignee.id,
                    assigneeName: i.assignee.name,
                    date: i.date.toISOString(),
                    notes: i.notes || undefined,
                    tutorAnswers: tutorAnswers,
                    liveAnimalCodes: i.tutor.liveAnimal.map(la => la.code).join(', ')
                };
            })
        );

        return interviewsWithPermission;
    }

    async getFormOptions(): Promise<GetFormOptionsInterviewOutput> {
        const assignees = await prisma.veterinarian.findMany({
            select: { id: true, name: true },
            orderBy: { name: 'asc' }
        });

        const tutors = await prisma.tutor.findMany({
            select: { id: true, name: true },
            orderBy: { name: 'asc' }
        });

        const tutorQuestions = await prisma.tutorQuestion.findMany({
            select: {
                id: true,
                text: true,
                multipleChoice: true,
                tutorAnswerOption: {
                    select: { id: true, text: true },
                    orderBy: { id: 'asc' }
                }
            },
            orderBy: { id: 'asc' }
        });

        return {
            assignees: assignees,
            tutors: tutors,
            tutorQuestions: tutorQuestions.map(q => ({
                id: q.id,
                text: q.text,
                multipleChoice: q.multipleChoice,
                options: q.tutorAnswerOption.map(o => ({ id: o.id, text: o.text })),
            }))
        };
    }

    // Verifica se as perguntas e opções informadas são válidas
    private async validateAnswers(answers: InterviewAnswerInput[]) {
        const questionIds = answers.map(a => a.questionId);
        if (new Set(questionIds).size !== questionIds.length) {
            throw new Error('Há mais de uma resposta para a mesma pergunta.');
        }

        const questions = await prisma.tutorQuestion.findMany({
            where: { id: { in: questionIds } },
            select: {
                id: true,
                multipleChoice: true,
                tutorAnswerOption: { select: { id: true } }
            }
        });
        const questionMap = new Map(questions.map(q => [q.id, q]));

        for (const answer of answers) {
            const question = questionMap.get(answer.questionId);
            if (!question) throw new Error('Pergunta não encontrada.');

            const optionIds = answer.answerOptionIds ?? [];
            if (new Set(optionIds).size !== optionIds.length) {
                throw new Error('A mesma opção foi marcada mais de uma vez.');
            }
            if (!question.multipleChoice && optionIds.length > 1) {
                throw new Error('Uma pergunta que não é de múltipla escolha recebeu mais de uma opção.');
            }
            const validOptionIds = new Set(question.tutorAnswerOption.map(o => o.id));
            if (optionIds.some(id => !validOptionIds.has(id))) {
                throw new Error('Uma das opções marcadas não pertence à pergunta.');
            }
        }
    }

    // Cria as respostas da entrevista com as opções marcadas
    private async createAnswers(tx: TransactionClient, tutorInterviewId: number, answers: InterviewAnswerInput[]) {
        for (const answer of answers) {
            await tx.tutorAnswer.create({
                data: {
                    tutorInterviewId: tutorInterviewId,
                    tutorQuestionId: answer.questionId,
                    text: answer.text?.trim() || null,
                    selectedOptions: {
                        create: (answer.answerOptionIds ?? []).map(optionId => ({ tutorAnswerOptionId: optionId }))
                    }
                }
            });
        }
    }

    async create(data: CreateInterviewInput, requesterId: string) {
        // Verifica se já existe entrevista para o tutor
        const existingInterview = await prisma.tutorInterview.findFirst({
            where: { tutorId: data.tutorId }
        });
        if (existingInterview) throw new Error('Já existe uma entrevista para este tutor.');

        await this.validateAnswers(data.answers);

        return prisma.$transaction(async (tx) => {
            // Cria a entrevista do tutor
            const interview = await tx.tutorInterview.create({
                data: {
                    assigneeId: data.assigneeId,
                    tutorId: data.tutorId,
                    date: new Date(data.date),
                    notes: data.notes || null
                }
            });

            // Cria as respostas
            await this.createAnswers(tx, interview.id, data.answers);

            // Audit log
            const changes = [
                {
                    table: this.tableName,
                    recordId: String(interview.id),
                    action: 'CREATE' as const,
                    newData: interview
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return interview;
        });
    }

    async update(recordId: number, data: UpdateInterviewInput, requesterId: string) {
        // Verifica se a entrevista existe
        const existing = await prisma.tutorInterview.findFirst({
            where: { id: recordId }
        });
        if (!existing) throw new Error('Entrevista não encontrada.');

        // Verifica duplicidade de tutor (outro registro)
        const duplicate = await prisma.tutorInterview.findFirst({
            where: {
                tutorId: data.tutorId,
                id: { not: recordId }
            }
        });
        if (duplicate) throw new Error('Já existe uma entrevista para este tutor.');

        await this.validateAnswers(data.answers);

        return prisma.$transaction(async (tx) => {
            // Atualiza a entrevista
            const interview = await tx.tutorInterview.update({
                where: { id: recordId },
                data: {
                    assigneeId: data.assigneeId,
                    tutorId: data.tutorId,
                    date: new Date(data.date),
                    notes: data.notes || null
                }
            });

            // Remove as respostas antigas (as opções marcadas são removidas em cascata) e recria
            await tx.tutorAnswer.deleteMany({
                where: { tutorInterviewId: recordId }
            });
            await this.createAnswers(tx, interview.id, data.answers);

            // Audit log
            const changes = [
                {
                    table: this.tableName,
                    recordId: String(interview.id),
                    action: 'UPDATE' as const,
                    newData: interview
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return interview;
        });
    }

    async delete(recordId: number, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            const existing = await tx.tutorInterview.findFirst({
                where: { id: recordId }
            });
            if (!existing) throw new Error('Entrevista não encontrada.');

            // Remove as respostas primeiro (as opções marcadas são removidas em cascata)
            await tx.tutorAnswer.deleteMany({
                where: { tutorInterviewId: recordId }
            });

            // Deleta a entrevista
            await tx.tutorInterview.delete({
                where: { id: recordId }
            });

            // Audit log
            const changes = [
                {
                    table: this.tableName,
                    recordId: String(recordId),
                    action: 'DELETE' as const,
                    oldData: existing
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return { message: 'Entrevista deletada com sucesso.' };
        });
    }
}
