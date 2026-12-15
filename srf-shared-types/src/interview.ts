import z from 'zod';

// Outputs
export const answerOutputSchema = z.object({
    questionId: z.number().int(),
    questionText: z.string(),
    // Opções marcadas e texto livre, prontos para exibição
    answerText: z.string(),
    answerOptionIds: z.array(z.number().int()),
    text: z.string().optional()
});

export const getAllInterviewOutputSchema = z.object({
    id: z.number().int(),
    canEdit: z.boolean(),
    createdByMe: z.boolean(),
    assigneeId: z.number().int(),
    assigneeName: z.string().nonempty(),
    tutorId: z.number().int(),
    tutorName: z.string(),
    date: z.string(),
    dateFormatted: z.string().optional(),
    notes: z.string().optional(),
    tutorAnswers: z.array(answerOutputSchema),
    // Campo auxiliar para filtragem pelos códigos dos animais do tutor
    liveAnimalCodes: z.string().optional()
});

// Form Options
export const questionOptionSchema = z.object({
    id: z.number().int(),
    text: z.string()
});

export const questionFormSchema = z.object({
    id: z.number().int(),
    text: z.string(),
    multipleChoice: z.boolean(),
    options: z.array(questionOptionSchema)
});

export const getFormOptionsInterviewOutputSchema = z.object({
    tutors: z.array(z.object({
        id: z.number().int(),
        name: z.string(),
    })),
    tutorQuestions: z.array(questionFormSchema),
    assignees: z.array(z.object({
        id: z.number().int(),
        name: z.string().nonempty(),
    }))
});

// Inputs
export const interviewAnswerInputSchema = z.object({
    questionId: z.number().int({ error: 'ID da pergunta inválido' }),
    text: z.string().optional().nullable(),
    // Uma opção, ou várias se a pergunta for de múltipla escolha
    answerOptionIds: z.array(z.number().int({ error: 'ID da opção inválido' })).optional(),
});

export const createInterviewInputSchema = z.object({
    tutorId: z.number().int({ error: 'ID do tutor inválido' }),
    date: z.string({ error: 'Data inválida' }),
    notes: z.string().optional(),
    answers: z.array(interviewAnswerInputSchema),
    assigneeId: z.number().int()
});

export const updateInterviewInputSchema = z.object({
    tutorId: z.number().int({ error: 'ID do tutor inválido' }),
    date: z.string({ error: 'Data inválida' }),
    notes: z.string().optional(),
    answers: z.array(interviewAnswerInputSchema),
    assigneeId: z.number().int()
});

// Types
export type AnswerOutput = z.infer<typeof answerOutputSchema>;
export type GetAllInterviewOutput = z.infer<typeof getAllInterviewOutputSchema>;
export type GetFormOptionsInterviewOutput = z.infer<typeof getFormOptionsInterviewOutputSchema>;
export type InterviewAnswerInput = z.infer<typeof interviewAnswerInputSchema>;
export type CreateInterviewInput = z.infer<typeof createInterviewInputSchema>;
export type UpdateInterviewInput = z.infer<typeof updateInterviewInputSchema>;
