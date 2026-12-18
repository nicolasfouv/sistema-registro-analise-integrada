import { prisma } from "../..";
import { AuditService } from "../auditService";
import {
    type GetAllTutorOutput,
    type GetFormOptionsTutorOutput,
    type CreateTutorInput,
    type UpdateTutorInput
} from "@sirai/shared-types";

export class TutorService {
    private auditService = new AuditService();
    private formId = 'tutor';
    private tableName = 'tutor';

    async getAll(requesterId: string): Promise<GetAllTutorOutput[]> {
        const tutors = await prisma.tutor.findMany({
            select: {
                id: true,
                name: true,
                genderId: true,
                gender: { select: { id: true, name: true } },
                birthDate: true,
                address: true,
                latitude: true,
                longitude: true,
                // Registros Associados
                liveAnimal: { select: { id: true } }
            },
            orderBy: {
                name: 'asc'
            }
        });

        const tutorsIds = tutors.map(t => t.id);

        const createLogs = await prisma.changeLog.findMany({
            where: {
                table: this.tableName,
                recordId: { in: tutorsIds.map(String) },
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

        const tutorsWithPermission = await Promise.all(
            tutors.map(async (t) => {
                const permission = await this.auditService.canUserEditRecord(requesterId, this.tableName, String(t.id), this.formId);

                return {
                    id: t.id,
                    name: t.name,
                    genderId: t.genderId,
                    genderName: t.gender.name,
                    birthDate: t.birthDate.toISOString(),
                    address: t.address || undefined,
                    canEdit: permission.canEdit,
                    createdByMe: creatorMap.get(String(t.id)) === requesterId,
                    hasLiveAnimal: t.liveAnimal.length > 0,
                    latitude: t.latitude || undefined,
                    longitude: t.longitude || undefined
                };
            })
        );

        return tutorsWithPermission;
    }

    async getFormOptions(): Promise<GetFormOptionsTutorOutput> {
        const genders = await prisma.enumGender.findMany({
            select: { id: true, name: true },
            orderBy: { name: 'asc' }
        });

        return { genders };
    }

    async create(data: CreateTutorInput, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            const tutor = await tx.tutor.create({
                data: {
                    name: data.name,
                    genderId: data.genderId,
                    birthDate: new Date(data.birthDate + 'T12:00:00Z'),
                    address: data.address || null,
                    latitude: data.latitude || null,
                    longitude: data.longitude || null
                }
            });

            const changes = [
                {
                    table: this.tableName,
                    recordId: String(tutor.id),
                    action: 'CREATE' as const,
                    newData: tutor
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return tutor;
        });
    }

    async update(recordId: number, data: UpdateTutorInput, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            const existingTutor = await tx.tutor.findUnique({
                where: { id: recordId }
            });
            if (!existingTutor) throw new Error('Tutor não encontrado.');

            const updatedTutor = await tx.tutor.update({
                where: { id: recordId },
                data: {
                    name: data.name,
                    genderId: data.genderId,
                    birthDate: new Date(data.birthDate + 'T12:00:00Z'),
                    address: data.address || null,
                    latitude: data.latitude || null,
                    longitude: data.longitude || null
                }
            });

            const changes = [
                {
                    table: this.tableName,
                    recordId: String(updatedTutor.id),
                    action: 'UPDATE' as const,
                    newData: updatedTutor,
                    oldData: existingTutor
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return updatedTutor;
        });
    }

    async delete(recordId: number, requesterId: string) {
        return prisma.$transaction(async (tx) => {
            const existingTutor = await tx.tutor.findUnique({
                where: { id: recordId }
            });
            if (!existingTutor) throw new Error('Tutor não encontrado.');

            const hasChildRecords =
                await tx.tutorInterview.count({
                    where: { tutorId: recordId },
                }) > 0 ||
                await tx.necropsy.count({
                    where: { tutorId: recordId },
                }) > 0;

            if (hasChildRecords) {
                throw new Error(
                    'Este tutor possui registros associados e não pode ser deletado. Remova os registros associados antes de deletar o tutor.'
                );
            }

            await tx.tutor.delete({
                where: { id: recordId }
            });

            const changes = [
                {
                    table: this.tableName,
                    recordId: String(existingTutor.id),
                    action: 'DELETE' as const,
                    oldData: existingTutor
                }
            ];
            await this.auditService.logTransaction(requesterId, this.formId, 'SUBMIT', changes);

            return { message: 'Tutor deletado com sucesso.' };
        });
    }
}
