import React, { useState, useEffect } from "react";
import { ModalPortal } from "../../../components/modalPortal";
import {
    type GetAllInterviewOutput,
    type GetFormOptionsInterviewOutput,
} from "@sirai/shared-types";
import {
    getInterviewFormOptions,
    createInterview,
    updateInterview
} from "../../../services/liveanimals/interviewService";

interface InterviewFormModalProps {
    interview?: GetAllInterviewOutput;
    close: () => void;
    refresh: () => void;
}

interface AnswerState {
    questionId: number;
    text: string;
    answerOptionIds: number[];
}

export function InterviewFormModal({ interview, close, refresh }: InterviewFormModalProps) {
    const isEditing = !!interview;

    const [loading, setLoading] = useState(false);
    const [error, setError] = useState<string | null>(null);
    const [options, setOptions] = useState<GetFormOptionsInterviewOutput | null>(null);

    const [selectedTutorId, setSelectedTutorId] = useState<number | ''>(interview?.tutorId ?? '');
    const [selectedDate, setSelectedDate] = useState<string>(
        interview?.date ? interview.date.split('T')[0] : ''
    );
    const [assigneeId, setAssigneeId] = useState<number | ''>(interview?.assigneeId ?? '');
    const [note, setNote] = useState<string>(interview?.notes ?? '');
    const [answers, setAnswers] = useState<AnswerState[]>([]);

    useEffect(() => {
        async function loadOptions() {
            try {
                const opts = await getInterviewFormOptions();
                setOptions(opts);

                // Inicializa as respostas (no modo edição, com as respostas existentes)
                const initialAnswers = opts.tutorQuestions.map(q => {
                    const existingAnswer = interview?.tutorAnswers.find(a => a.questionId === q.id);
                    if (!existingAnswer) {
                        return { questionId: q.id, text: '', answerOptionIds: [] };
                    }
                    const validOptionIds = new Set(q.options.map(o => o.id));
                    const answerOptionIds = existingAnswer.answerOptionIds.filter(id => validOptionIds.has(id));
                    return {
                        questionId: q.id,
                        // Sem opção marcada, answerText traz o texto ou a quantidade registrada
                        text: existingAnswer.text ?? (answerOptionIds.length === 0 ? existingAnswer.answerText : ''),
                        answerOptionIds: answerOptionIds,
                    };
                });
                setAnswers(initialAnswers);
            } catch (error) {
                console.error(error);
            }
        }
        loadOptions();
    }, []);

    function updateAnswerText(questionId: number, value: string) {
        setAnswers(prev => prev.map(a => a.questionId === questionId ? { ...a, text: value } : a));
    }

    // Pergunta de escolha única: substitui a opção marcada
    function selectOption(questionId: number, optionId: number | null) {
        setAnswers(prev => prev.map(a => a.questionId === questionId
            ? { ...a, answerOptionIds: optionId ? [optionId] : [] }
            : a));
    }

    // Pergunta de múltipla escolha: marca ou desmarca a opção
    function toggleOption(questionId: number, optionId: number, checked: boolean) {
        setAnswers(prev => prev.map(a => {
            if (a.questionId !== questionId) return a;
            const answerOptionIds = checked
                ? [...a.answerOptionIds.filter(id => id !== optionId), optionId]
                : a.answerOptionIds.filter(id => id !== optionId);
            return { ...a, answerOptionIds };
        }));
    }

    async function handleSubmit(e: React.FormEvent) {
        e.preventDefault();
        if (!selectedTutorId) {
            setError('Selecione um tutor.');
            return;
        }
        if (!selectedDate) {
            setError('Informe a data da realização.');
            return;
        }

        setLoading(true);
        setError(null);
        try {
            const data = {
                tutorId: Number(selectedTutorId),
                assigneeId: Number(assigneeId),
                date: selectedDate,
                notes: note || undefined,
                answers: answers.map(a => ({
                    questionId: a.questionId,
                    text: a.text.trim() || null,
                    answerOptionIds: a.answerOptionIds,
                })),
            };
            if (isEditing && interview) {
                await updateInterview(interview.id, data);
            } else {
                await createInterview(data);
            }
            refresh();
            close();
        } catch (error: any) {
            setError(error.response?.data?.error || 'Erro ao salvar.');
        } finally {
            setLoading(false);
        }
    }

    function handleClearAnswers() {
        setAnswers(prev => prev.map(a => ({
            ...a,
            text: '',
            answerOptionIds: [],
        })));
    }

    if (!options) {
        return (
            <ModalPortal>
                <div className="flex justify-center items-center fixed top-0 left-0 w-full h-full bg-black/50 z-100">
                    <div className="bg-white rounded-2xl shadow-xl p-10">Carregando opções...</div>
                </div>
            </ModalPortal>
        );
    }

    return (
        <ModalPortal>
            <div onMouseDown={close} className="modal-overlay flex justify-center items-center fixed top-0 left-0 w-full h-full bg-black/50 z-100 overflow-y-auto p-4">
                <div onMouseDown={(e) => e.stopPropagation()} className="modal relative flex flex-col overflow-y-auto bg-white justify-center items-center rounded-2xl shadow-xl px-10 pt-12 pb-6 gap-5 w-260 max-h-[90vh]">
                    <button onClick={() => close()} className="absolute text-text-main hover:text-standard-red font-bold text-xl cursor-pointer leading-none top-3 right-3" title="Fechar">✕</button>
                    <h2 className="absolute top-2 text-2xl text-standard-blue font-bold">
                        {isEditing ? 'Editando Entrevista' : 'Nova Entrevista'}
                    </h2>

                    <form onSubmit={handleSubmit} className="w-full flex flex-col overflow-y-auto gap-4 mt-2 flex-1 min-h-0">
                        {/* Dados da Entrevista */}
                        <fieldset className="border border-border rounded p-4">
                            <legend className="text-sm font-bold text-standard-blue px-2">Dados da Entrevista</legend>
                            <div className="grid grid-cols-3 gap-4">
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Tutor</label>
                                    <select
                                        value={selectedTutorId}
                                        onChange={(e) => setSelectedTutorId(e.target.value ? Number(e.target.value) : '')}
                                        className="border border-border rounded p-2 bg-white h-10"
                                        required
                                    >
                                        <option value="">Selecione...</option>
                                        {options.tutors.map(t => (
                                            <option key={t.id} value={t.id}>{t.name}</option>
                                        ))}
                                    </select>
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Data da Realização</label>
                                    <input
                                        type="date"
                                        value={selectedDate}
                                        onChange={(e) => setSelectedDate(e.target.value)}
                                        className="border border-border rounded p-2 bg-white h-10"
                                        required
                                    />
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Responsável</label>
                                    <select value={assigneeId} onChange={(e) => setAssigneeId(e.target.value ? Number(e.target.value) : '')} className="border border-border rounded p-2 bg-white h-10" required>
                                        <option value="">Selecione...</option>
                                        {options.assignees.map(assignee => (<option key={assignee.id} value={assignee.id}>{assignee.name}</option>))}
                                    </select>
                                </div>
                            </div>
                        </fieldset>

                        {/* Perguntas da Entrevista */}
                        <fieldset className="relative border border-border rounded p-4">
                            <legend className="text-sm font-bold text-standard-blue px-2">Respostas da Entrevista</legend>
                            <div className="absolute top-[-24px] right-2 bg-white px-2 rounded">
                                <button
                                    type="button"
                                    onClick={() => handleClearAnswers()}
                                    className="text-standard-blue font-bold text-xs cursor-pointer"
                                    title="Limpar respostas"
                                >
                                    ⭯ Limpar
                                </button>
                            </div>
                            <div className="grid grid-cols-1 gap-4">
                                {options.tutorQuestions.map(question => {
                                    const answer = answers.find(a => a.questionId === question.id);
                                    const hasOptions = question.options.length > 0;

                                    return (
                                        <div key={question.id} className="flex flex-col">
                                            <label className="text-sm font-bold mb-1 text-left">{question.text}</label>
                                            {hasOptions && !question.multipleChoice && (
                                                <select
                                                    value={answer?.answerOptionIds[0] ?? ''}
                                                    onChange={(e) => selectOption(question.id, e.target.value ? Number(e.target.value) : null)}
                                                    className="border border-border rounded p-2 bg-white h-10 mb-1"
                                                >
                                                    <option value="">Selecione...</option>
                                                    {question.options.map(opt => (
                                                        <option key={opt.id} value={opt.id}>{opt.text}</option>
                                                    ))}
                                                </select>
                                            )}
                                            {hasOptions && question.multipleChoice && (
                                                <div className="flex flex-wrap gap-x-4 gap-y-1 border border-border rounded p-2 bg-white mb-1">
                                                    {question.options.map(opt => (
                                                        <label key={opt.id} className="flex items-center gap-2 text-sm cursor-pointer">
                                                            <input
                                                                type="checkbox"
                                                                checked={answer?.answerOptionIds.includes(opt.id) ?? false}
                                                                onChange={(e) => toggleOption(question.id, opt.id, e.target.checked)}
                                                            />
                                                            {opt.text}
                                                        </label>
                                                    ))}
                                                </div>
                                            )}
                                            <input
                                                type="text"
                                                value={answer?.text ?? ''}
                                                onChange={(e) => updateAnswerText(question.id, e.target.value)}
                                                className="border border-border rounded p-2 bg-white h-10"
                                                placeholder={hasOptions ? "Complemento (opcional)..." : "Digite a resposta..."}
                                            />
                                        </div>
                                    );
                                })}
                            </div>
                        </fieldset>

                        <div className="flex flex-col">
                            <label className="text-sm font-bold mb-1 text-left">Observações (Opcional)</label>
                            <textarea
                                value={note}
                                onChange={(e) => setNote(e.target.value)}
                                className="border border-border rounded p-2 bg-white resize-none"
                                rows={3}
                                placeholder="Digite as observações..."
                            />
                        </div>

                        {error && <p className="text-red-500 text-sm">{error}</p>}

                        <div className="flex justify-center items-center gap-5 mt-2">
                            <button type="submit" className="bg-standard-blue text-white text-xl font-bold py-2 px-5 rounded-xl cursor-pointer" disabled={loading}>
                                {loading ? 'Salvando...' : 'Salvar'}
                            </button>
                            <button type="button" onClick={() => close()} className="bg-standard-blue text-white text-xl font-bold py-2 px-5 rounded-xl cursor-pointer">
                                Cancelar
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </ModalPortal>
    )
}
