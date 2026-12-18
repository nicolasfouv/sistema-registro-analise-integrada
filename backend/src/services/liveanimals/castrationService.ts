import { prisma } from "../..";
import { AuditService } from "../auditService";
import {
    type GetAllCastrationOutput,
    type GetFormOptionsCastrationOutput,
    type CreateCastrationInput,
    type UpdateCastrationInput
} from "@sirai/shared-types";

export class CastrationService {
    private auditService = new AuditService();
    private formId = 'castracao';

    async getAll(userId: string): Promise<GetAllCastrationOutput[]> {
        const castrations = await prisma.castration.findMany({
            select: {
                id: true,
                liveAnimal: { select: { id: true, code: true } },
                veterinarianVisit: {
                    select: {
                        id: true,
                        date: true,
                    }
                },
                assignee: { select: { id: true, name: true } },
                date: true,
                note: true
            },
            orderBy: {
                date: 'desc'
            }
        });

        const castrationIds = castrations.map(c => c.id);

        const createLogs = await prisma.changeLog.findMany({
            where: {
                table: 'castration',
                recordId: { in: castrationIds.map(String) },
                action: 'CREATE',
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

        const castrationsWithPermission = await Promise.all(
            castrations.map(async (c) => {
                const permission = await this.auditService.canUserEditRecord(userId, 'castration', String(c.id), this.formId);
                return {
                    id: c.id,
                    canEdit: permission.canEdit,
                    createdByMe: creatorMap.get(String(c.id)) === userId,
                    liveAnimalId: c.liveAnimal.id,
                    liveAnimalCode: c.liveAnimal.code,
                    veterinarianVisitId: c.veterinarianVisit?.id || undefined,
                    veterinarianVisitDate: c.veterinarianVisit?.date.toISOString() || undefined,
                    assigneeId: c.assignee?.id || undefined,
                    assigneeName: c.assignee?.name || undefined,
                    date: c.date.toISOString(),
                    note: c.note || undefined,
                    hasVeterinarianVisit: !!c.veterinarianVisit
                };
            })
        );

        return castrationsWithPermission;
    }

    async getFormOptions(): Promise<GetFormOptionsCastrationOutput> {
        const [liveAnimals, assignees, veterinarianVisits] = await Promise.all([
            prisma.liveAnimal.findMany({
                select: { id: true, code: true },
                where: { active: true },
                orderBy: { code: 'asc' }
            }),
            prisma.veterinarian.findMany({
                select: { id: true, name: true },
                orderBy: { name: 'asc' }
            }),
            prisma.veterinarianVisit.findMany({
                select: {
                    id: true,
                    date: true,
                    liveAnimal: { select: { id: true, code: true } }
                },
                orderBy: {
                    date: 'desc'
                }
            })
        ]);

        return {
            liveAnimals: liveAnimals,
            veterinarianVisits: veterinarianVisits.map(v => ({
                id: v.id,
                date: v.date.toISOString(),
                liveAnimal: {
                    id: v.liveAnimal.id,
                    code: v.liveAnimal.code
                }
            })),
            assignees: assignees
        };
    }

    async create(data: CreateCastrationInput, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            // Verifica se o animal já possui castração
            const existingCastration = await tx.castration.findUnique({
                where: { liveAnimalId: data.liveAnimalId }
            });
            if (existingCastration) throw new Error('Este animal já possui uma castração registrada.');

            //Verifica se a data da castração é maior que a data do nascimento do animal
            const animal = await tx.liveAnimal.findUnique({
                where: { id: data.liveAnimalId }
            });
            if (animal) {
                const animalBirthDate = animal.birthDate ? new Date(animal.birthDate) : null;
                const castrationDate = new Date(data.date);
                if (animalBirthDate && castrationDate < animalBirthDate) throw new Error('A data da castração deve ser maior que a data de nascimento do animal.');
            }

            // Verifica se a visita veterinária existe (opcional)
            if (data.veterinarianVisitId) {
                const existingVisit = await tx.veterinarianVisit.findUnique({
                    where: { id: data.veterinarianVisitId }
                });
                if (!existingVisit) throw new Error('Visita veterinária não encontrada.');

                // Verifica se a visita já está associada a outra castração
                const visitCastration = await tx.castration.findUnique({
                    where: { veterinarianVisitId: data.veterinarianVisitId }
                });
                if (visitCastration) throw new Error('Esta visita veterinária já possui uma castração associada.');

                // Quando há visita associada, a data da castração deve ser a mesma da visita
                const visitDateStr = existingVisit.date.toISOString().slice(0, 10);
                const castDateStr = data.date.slice(0, 10);
                if (visitDateStr !== castDateStr) {
                    throw new Error('A data da castração deve ser a mesma da data da visita veterinária associada.');
                }
            }

            // Cria a castração
            const castration = await tx.castration.create({
                data: {
                    liveAnimalId: data.liveAnimalId,
                    assigneeId: data.assigneeId || null,
                    veterinarianVisitId: data.veterinarianVisitId || null,
                    date: new Date(data.date + 'T12:00:00'),
                    note: data.note || null
                }
            });

            // Audit log
            const changes = [
                {
                    table: 'castration',
                    recordId: String(castration.id),
                    action: 'CREATE' as const,
                    newData: castration
                }
            ];

            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return castration;
        });
    }

    async update(recordId: number, data: UpdateCastrationInput, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            // Verifica se a castração existe
            const existingCastration = await tx.castration.findUnique({
                where: { id: recordId }
            });
            if (!existingCastration) throw new Error('Castração não encontrada.');

            // Verifica se o animal já possui outra castração (se mudou o animal)
            if (data.liveAnimalId !== existingCastration.liveAnimalId) {
                const animalCastration = await tx.castration.findUnique({
                    where: { liveAnimalId: data.liveAnimalId }
                });
                if (animalCastration) throw new Error('Este animal já possui uma castração registrada.');
            }

            //Verifica se a data da castração é maior que a data do nascimento do animal
            const animal = await tx.liveAnimal.findUnique({
                where: { id: data.liveAnimalId }
            });
            if (animal) {
                const animalBirthDate = animal.birthDate ? new Date(animal.birthDate) : null;
                const castrationDate = new Date(data.date);
                if (animalBirthDate && castrationDate < animalBirthDate) throw new Error('A data da castração deve ser maior que a data de nascimento do animal.');
            }

            // Verifica se a visita veterinária existe (opcional)
            if (data.veterinarianVisitId) {
                const existingVisit = await tx.veterinarianVisit.findUnique({
                    where: { id: data.veterinarianVisitId }
                });
                if (!existingVisit) throw new Error('Visita veterinária não encontrada.');

                // Verifica se a visita já está associada a outra castração
                const visitCastration = await tx.castration.findUnique({
                    where: { veterinarianVisitId: data.veterinarianVisitId }
                });
                if (visitCastration && visitCastration.id !== recordId) {
                    throw new Error('Esta visita veterinária já possui uma castração associada.');
                }

                // Quando há visita associada, a data da castração deve ser a mesma da visita
                const visitDateStr = existingVisit.date.toISOString().slice(0, 10);
                const castDateStr = data.date.slice(0, 10);
                if (visitDateStr !== castDateStr) {
                    throw new Error('A data da castração deve ser a mesma da data da visita veterinária associada.');
                }
            }

            // Atualiza a castração
            const castration = await tx.castration.update({
                where: { id: recordId },
                data: {
                    liveAnimalId: data.liveAnimalId,
                    assigneeId: data.assigneeId || null,
                    veterinarianVisitId: data.veterinarianVisitId || null,
                    date: new Date(data.date + 'T12:00:00'),
                    note: data.note || null
                }
            });

            // Audit log
            const changes = [
                {
                    table: 'castration',
                    recordId: String(castration.id),
                    action: 'UPDATE' as const,
                    oldData: existingCastration,
                    newData: castration
                }
            ];

            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return castration;
        });
    }

    async delete(recordId: number, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            // Verifica se a castração existe
            const existingCastration = await tx.castration.findUnique({
                where: { id: recordId }
            });
            if (!existingCastration) throw new Error('Castração não encontrada.');

            // Deleta a castração
            await tx.castration.delete({
                where: { id: recordId }
            });

            // Audit log
            const changes = [
                {
                    table: 'castration',
                    recordId: String(recordId),
                    action: 'DELETE' as const,
                    oldData: existingCastration
                }
            ];

            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return { message: 'Castração deletada com sucesso.' };
        });
    }
}
