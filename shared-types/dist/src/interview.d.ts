import z from 'zod';
export declare const answerOutputSchema: z.ZodObject<{
    questionId: z.ZodNumber;
    questionText: z.ZodString;
    answerText: z.ZodString;
    answerOptionIds: z.ZodArray<z.ZodNumber>;
    text: z.ZodOptional<z.ZodString>;
}, z.z.core.$strip>;
export declare const getAllInterviewOutputSchema: z.ZodObject<{
    id: z.ZodNumber;
    canEdit: z.ZodBoolean;
    createdByMe: z.ZodBoolean;
    assigneeId: z.ZodNumber;
    assigneeName: z.ZodString;
    tutorId: z.ZodNumber;
    tutorName: z.ZodString;
    date: z.ZodString;
    dateFormatted: z.ZodOptional<z.ZodString>;
    notes: z.ZodOptional<z.ZodString>;
    tutorAnswers: z.ZodArray<z.ZodObject<{
        questionId: z.ZodNumber;
        questionText: z.ZodString;
        answerText: z.ZodString;
        answerOptionIds: z.ZodArray<z.ZodNumber>;
        text: z.ZodOptional<z.ZodString>;
    }, z.z.core.$strip>>;
    liveAnimalCodes: z.ZodOptional<z.ZodString>;
}, z.z.core.$strip>;
export declare const questionOptionSchema: z.ZodObject<{
    id: z.ZodNumber;
    text: z.ZodString;
}, z.z.core.$strip>;
export declare const questionFormSchema: z.ZodObject<{
    id: z.ZodNumber;
    text: z.ZodString;
    multipleChoice: z.ZodBoolean;
    options: z.ZodArray<z.ZodObject<{
        id: z.ZodNumber;
        text: z.ZodString;
    }, z.z.core.$strip>>;
}, z.z.core.$strip>;
export declare const getFormOptionsInterviewOutputSchema: z.ZodObject<{
    tutors: z.ZodArray<z.ZodObject<{
        id: z.ZodNumber;
        name: z.ZodString;
    }, z.z.core.$strip>>;
    tutorQuestions: z.ZodArray<z.ZodObject<{
        id: z.ZodNumber;
        text: z.ZodString;
        multipleChoice: z.ZodBoolean;
        options: z.ZodArray<z.ZodObject<{
            id: z.ZodNumber;
            text: z.ZodString;
        }, z.z.core.$strip>>;
    }, z.z.core.$strip>>;
    assignees: z.ZodArray<z.ZodObject<{
        id: z.ZodNumber;
        name: z.ZodString;
    }, z.z.core.$strip>>;
}, z.z.core.$strip>;
export declare const interviewAnswerInputSchema: z.ZodObject<{
    questionId: z.ZodNumber;
    text: z.ZodNullable<z.ZodOptional<z.ZodString>>;
    answerOptionIds: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
}, z.z.core.$strip>;
export declare const createInterviewInputSchema: z.ZodObject<{
    tutorId: z.ZodNumber;
    date: z.ZodString;
    notes: z.ZodOptional<z.ZodString>;
    answers: z.ZodArray<z.ZodObject<{
        questionId: z.ZodNumber;
        text: z.ZodNullable<z.ZodOptional<z.ZodString>>;
        answerOptionIds: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
    }, z.z.core.$strip>>;
    assigneeId: z.ZodNumber;
}, z.z.core.$strip>;
export declare const updateInterviewInputSchema: z.ZodObject<{
    tutorId: z.ZodNumber;
    date: z.ZodString;
    notes: z.ZodOptional<z.ZodString>;
    answers: z.ZodArray<z.ZodObject<{
        questionId: z.ZodNumber;
        text: z.ZodNullable<z.ZodOptional<z.ZodString>>;
        answerOptionIds: z.ZodOptional<z.ZodArray<z.ZodNumber>>;
    }, z.z.core.$strip>>;
    assigneeId: z.ZodNumber;
}, z.z.core.$strip>;
export type AnswerOutput = z.infer<typeof answerOutputSchema>;
export type GetAllInterviewOutput = z.infer<typeof getAllInterviewOutputSchema>;
export type GetFormOptionsInterviewOutput = z.infer<typeof getFormOptionsInterviewOutputSchema>;
export type InterviewAnswerInput = z.infer<typeof interviewAnswerInputSchema>;
export type CreateInterviewInput = z.infer<typeof createInterviewInputSchema>;
export type UpdateInterviewInput = z.infer<typeof updateInterviewInputSchema>;
//# sourceMappingURL=interview.d.ts.map