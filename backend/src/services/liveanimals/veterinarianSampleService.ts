import { prisma } from "../..";
import { AuditService } from "../auditService";
import {
    type GetAllVeterinarianSampleOutput,
    type GetFormOptionsVeterinarianSampleOutput,
    type CreateVeterinarianSampleInput,
    type UpdateVeterinarianSampleInput,
    type SendVeterinarianSample
} from "@sirai/shared-types";

type TransactionClient = Parameters<Parameters<typeof prisma.$transaction>[0]>[0];

export class VeterinarianSampleService {
    private auditService = new AuditService();
    private formId = 'amostras-av';
    private tableName = 'sampleAllocationVeterinarian';

    async getAll(userId: string): Promise<GetAllVeterinarianSampleOutput[]> {
        const samples = await prisma.sampleAllocationVeterinarian.findMany({
            select: {
                id: true,
                veterinarianVisit: {
                    select: {
                        id: true, date: true,
                        liveAnimal: { select: { id: true, code: true } },
                        assignee: { select: { id: true, name: true } },
                        stoolAnalysis: { select: { id: true } }
                    }
                },
                sampleType: { select: { id: true, description: true } },
                imageLink: true,
                note: true,
                sendSampleVeterinarian: {
                    select: {
                        id: true,
                        storage: { select: { id: true, name: true } },
                        destination: { select: { id: true, name: true } },
                        status: { select: { id: true, name: true } },
                        sendDate: true,
                        note: true
                    },
                    orderBy: { sendDate: 'asc' }
                },
            },
            orderBy: {
                veterinarianVisit: {
                    date: 'desc'
                }
            }
        });

        const sampleIds = samples.map(s => s.id);

        const createLogs = await prisma.changeLog.findMany({
            where: {
                table: this.tableName,
                recordId: { in: sampleIds.map(String) },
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

        const samplesWithPermission = await Promise.all(
            samples.map(async (s) => {
                const permission = await this.auditService.canUserEditRecord(userId, this.tableName, String(s.id), this.formId);
                return {
                    id: s.id,
                    canEdit: permission.canEdit,
                    createdByMe: creatorMap.get(String(s.id)) === userId,
                    veterinarianVisitId: s.veterinarianVisit.id,
                    veterinarianVisitDate: s.veterinarianVisit.date.toISOString(),
                    liveAnimalId: s.veterinarianVisit.liveAnimal.id,
                    liveAnimalCode: s.veterinarianVisit.liveAnimal.code,
                    veterinarianVisitAssigneeName: s.veterinarianVisit.assignee.name,
                    sampleTypeId: s.sampleType.id,
                    sampleTypeDescription: s.sampleType.description,
                    imageLink: s.imageLink || undefined,
                    note: s.note || undefined,
                    sendSamples: s.sendSampleVeterinarian.map(sends => ({
                        id: sends.id,
                        storageId: sends.storage.id,
                        storageName: sends.storage.name,
                        destinationId: sends.destination.id,
                        destinationName: sends.destination.name,
                        statusId: sends.status.id,
                        statusName: sends.status.name,
                        sendDate: sends.sendDate.toISOString(),
                        note: sends.note || undefined
                    })),
                    hasStoolAnalysis: s.veterinarianVisit.stoolAnalysis.length > 0 && s.sampleType.description.toLowerCase().includes('fezes')
                };
            })
        );

        return samplesWithPermission;
    }

    async getFormOptions(): Promise<GetFormOptionsVeterinarianSampleOutput> {
        const [veterinarianVisits, sampleTypes, status, storages, destinations] = await Promise.all([
            prisma.veterinarianVisit.findMany({
                select: {
                    id: true,
                    date: true,
                    liveAnimal: { select: { id: true, code: true } }
                },
                orderBy: { date: 'desc' }
            }),
            prisma.veterinarianSampleType.findMany({
                select: { id: true, description: true },
                orderBy: { description: 'asc' }
            }),
            prisma.enumVeterinarianSampleAllocationStatus.findMany({
                select: { id: true, name: true },
                orderBy: { name: 'asc' }
            }),
            prisma.storage.findMany({
                select: { id: true, name: true },
                orderBy: { name: 'asc' }
            }),
            prisma.destinationSample.findMany({
                select: { id: true, name: true },
                orderBy: { name: 'asc' }
            })
        ]);

        return {
            veterinarianVisits: veterinarianVisits.map(v => ({
                id: v.id,
                date: v.date.toISOString(),
                liveAnimal: { id: v.liveAnimal.id, code: v.liveAnimal.code },
            })),
            sampleTypes, status, storages, destinations
        };
    }

    async create(data: CreateVeterinarianSampleInput, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            // Verifica se a visita veterinária existe
            const existingVisit = await tx.veterinarianVisit.findUnique({
                where: {
                    id: data.veterinarianVisitId
                }
            });
            if (!existingVisit) throw new Error('Visita veterinária não encontrada.');

            // Verifica se o tipo de amostra existe
            const existingSampleType = await tx.veterinarianSampleType.findUnique({
                where: {
                    id: data.sampleTypeId
                }
            });
            if (!existingSampleType) throw new Error('Tipo de amostra não encontrado.');

            // Verifica se a amostra já existe
            const existingSample = await tx.sampleAllocationVeterinarian.findFirst({
                where: {
                    veterinarianVisitId: data.veterinarianVisitId,
                    sampleTypeId: data.sampleTypeId
                }
            });
            if (existingSample) throw new Error('Não é possível criar amostras que compartilhem visita veteriária e tipo.');

            // Cria a amostra veterinária
            const sample = await tx.sampleAllocationVeterinarian.create({
                data: {
                    veterinarianVisitId: data.veterinarianVisitId,
                    sampleTypeId: data.sampleTypeId,
                    imageLink: data.imageLink || null,
                    note: data.note || null
                }
            });

            if (data.sendSamples) {
                await this.validateSendSamples(tx, data.sendSamples, existingVisit.date);
            }

            // Cria as amostras enviadas
            const sendSamples: any[] = [];
            if (data.sendSamples) {
                for (const sendSample of data.sendSamples) {
                    const sendSampleCreated = await tx.sendSampleVeterinarian.create({
                        data: {
                            sampleAllocationVeterinarianId: sample.id,
                            storageId: sendSample.storageId,
                            destinationId: sendSample.destinationId,
                            statusId: sendSample.statusId,
                            sendDate: new Date(sendSample.sendDate + 'T12:00:00'),
                            note: sendSample.note || null
                        }
                    });
                    sendSamples.push(sendSampleCreated);
                }
            }

            // Audit log
            const changes = [
                {
                    table: this.tableName,
                    recordId: String(sample.id),
                    action: 'CREATE' as const,
                    newData: sample

                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return { sample, sendSamples };
        });
    }

    async update(recordId: number, data: UpdateVeterinarianSampleInput, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            // Verifica se a amostra veterinária existe
            const existingSample = await tx.sampleAllocationVeterinarian.findUnique({
                where: { id: recordId },
                include: { sendSampleVeterinarian: true }
            });
            if (!existingSample) throw new Error('Amostra veterinária não encontrada.');

            // Verifica se a visita veterinária existe
            const existingVisit = await tx.veterinarianVisit.findUnique({
                where: {
                    id: data.veterinarianVisitId
                }
            });
            if (!existingVisit) throw new Error('Visita veterinária não encontrada.');

            // Verifica se o tipo de amostra existe
            const existingSampleType = await tx.veterinarianSampleType.findUnique({
                where: {
                    id: data.sampleTypeId
                }
            });
            if (!existingSampleType) throw new Error('Tipo de amostra não encontrado.');

            // Verifica se a nova amostra veterinária já existe
            const existingSampleWithSameData = await tx.sampleAllocationVeterinarian.findFirst({
                where: {
                    veterinarianVisitId: data.veterinarianVisitId,
                    sampleTypeId: data.sampleTypeId,
                    id: { not: recordId }
                }
            });
            if (existingSampleWithSameData) throw new Error('Não foi possível atualizar a amostra veterinária, pois já existe uma amostra que compartilha a mesma visita veterinária e tipo de amostra.');

            // Atualiza a amostra veterinária
            const sample = await tx.sampleAllocationVeterinarian.update({
                where: { id: recordId },
                data: {
                    veterinarianVisitId: data.veterinarianVisitId,
                    sampleTypeId: data.sampleTypeId,
                    imageLink: data.imageLink || null,
                    note: data.note || null,
                }
            });

            if (data.sendSamples) {
                await this.validateSendSamples(tx, data.sendSamples, existingVisit.date);
            }

            // Deleta as amostras enviadas antigas
            await tx.sendSampleVeterinarian.deleteMany({
                where: { sampleAllocationVeterinarianId: sample.id }
            });

            // Cria as amostras enviadas novas
            const sendSamples: any[] = [];
            if (data.sendSamples) {
                for (const sendSample of data.sendSamples) {
                    const sendSampleCreated = await tx.sendSampleVeterinarian.create({
                        data: {
                            sampleAllocationVeterinarianId: sample.id,
                            storageId: sendSample.storageId,
                            destinationId: sendSample.destinationId,
                            statusId: sendSample.statusId,
                            sendDate: new Date(sendSample.sendDate + 'T12:00:00'),
                            note: sendSample.note || null
                        }
                    });
                    sendSamples.push(sendSampleCreated);
                }
            }

            // Audit log
            const changes = [
                {
                    table: this.tableName,
                    recordId: String(sample.id),
                    action: 'UPDATE' as const,
                    oldData: existingSample,
                    newData: sample
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return { sample, sendSamples };
        });
    }

    async delete(recordId: number, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            // Verifica se a amostra veterinária existe
            const existingSample = await tx.sampleAllocationVeterinarian.findUnique({
                where: { id: recordId },
                include: {
                    sendSampleVeterinarian: true
                }
            });
            if (!existingSample) throw new Error('Amostra veterinária não encontrada.');

            // Salva dados para o audit log
            const oldData = {
                ...existingSample,
                sendSamples: existingSample.sendSampleVeterinarian
            };

            // Verifica se há algum registro ligado a amostra (que não seja amostras enviadas)
            // Atualmente não há registros "fora" da página de amostra veterinária que dependam dela.

            // Deleta as amostras enviadas
            await tx.sendSampleVeterinarian.deleteMany({
                where: { sampleAllocationVeterinarianId: recordId }
            });

            // Deleta a amostra veterinária
            await tx.sampleAllocationVeterinarian.delete({
                where: { id: recordId }
            });

            // Audit log
            const changes = [
                {
                    table: this.tableName,
                    recordId: String(recordId),
                    action: 'DELETE' as const,
                    oldData: oldData
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'DELETE', changes);

            return { message: 'Amostra veterinária deletada com sucesso.' };
        });
    }

    // Valida os envios: armazenamento, destino e status cadastrados e data de envio não anterior à data da visita
    private async validateSendSamples(tx: TransactionClient, sendSamples: SendVeterinarianSample[], visitDateValue: Date) {
        const storageIds = [...new Set(sendSamples.map(s => s.storageId))];
        const destinationIds = [...new Set(sendSamples.map(s => s.destinationId))];
        const statusIds = [...new Set(sendSamples.map(s => s.statusId))];

        const [storages, destinations, status] = await Promise.all([
            tx.storage.count({ where: { id: { in: storageIds } } }),
            tx.destinationSample.count({ where: { id: { in: destinationIds } } }),
            tx.enumVeterinarianSampleAllocationStatus.count({ where: { id: { in: statusIds } } })
        ]);
        if (storages !== storageIds.length) throw new Error('Armazenamento não encontrado.');
        if (destinations !== destinationIds.length) throw new Error('Destino não encontrado.');
        if (status !== statusIds.length) throw new Error('Status não encontrado.');

        const visitDate = new Date(visitDateValue);
        visitDate.setUTCHours(0, 0, 0, 0);
        sendSamples.forEach(sendSample => {
            const sendDate = new Date(sendSample.sendDate + 'T00:00:00Z');
            if (sendDate < visitDate) throw new Error('A data de envio da amostra não pode ser anterior à data da visita veterinária.');
        });
    }

}
