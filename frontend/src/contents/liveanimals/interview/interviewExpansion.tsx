import { useState } from "react";
import { type GetAllInterviewOutput } from "@sirai/shared-types";
import { InterviewFormModal } from "./formInterviewModal";
import { DeleteInterviewModal } from "./deleteInterviewModal";
import { TutorSideDrawer } from "../tutor/tutorSideDrawer";

export function InterviewExpansion({ item, close, refresh }: { item: GetAllInterviewOutput; close: () => void; refresh: () => void }) {
    const [showFormModal, setShowFormModal] = useState(false);
    const [showDeleteModal, setShowDeleteModal] = useState(false);
    const [showTutorDrawer, setShowTutorDrawer] = useState(false);

    return (
        <>
            {showFormModal && (
                <InterviewFormModal
                    interview={item}
                    close={() => setShowFormModal(false)}
                    refresh={refresh}
                />
            )}
            {showDeleteModal && (
                <DeleteInterviewModal
                    interview={item}
                    close={() => setShowDeleteModal(false)}
                    refresh={refresh}
                />
            )}
            {showTutorDrawer && (
                <TutorSideDrawer
                    filters={{ tutorId: item.tutorId }}
                    onClose={() => setShowTutorDrawer(false)}
                />
            )}

            {/* Cabeçalho */}
            <div className="sticky top-0 z-10 bg-form-bg pb-2">
                <div className="flex justify-between items-center pb-1 mb-2 border-b border-gray-600">
                    <h3 className="font-bold text-text-main uppercase">Detalhes da Entrevista</h3>
                    <div className="flex gap-2 text-xs font-bold uppercase">
                        {item.canEdit && (
                            <button onClick={() => setShowFormModal(true)} className="text-button-green uppercase cursor-pointer">
                                Editar
                            </button>
                        )}
                        {item.canEdit && (
                            <button onClick={() => setShowDeleteModal(true)} className="text-button-red uppercase cursor-pointer">
                                Excluir
                            </button>
                        )}
                        <button onClick={close} className="text-standard-blue uppercase cursor-pointer">Recolher</button>
                    </div>
                </div>
                <div className="flex gap-2 w-full text-sm">
                    <div className="flex flex-col w-3/12">
                        <label className="ml-1 font-bold">Tutor</label>
                        <input type="text" disabled value={item.tutorName} className="mb-2 border border-border rounded px-2 py-1 text-text-input" />
                    </div>
                    <div className="flex flex-col w-2/12">
                        <label className="ml-1 font-bold">Data da Realização</label>
                        <input type="text" disabled value={item.dateFormatted || ''} className="mb-2 border border-border rounded px-2 py-1 text-text-input" />
                    </div>
                    <div className="flex flex-col w-6/12">
                        <label className="ml-1 font-bold">Responsável</label>
                        <input type="text" disabled value={item.assigneeName} className="mb-2 border border-border rounded px-2 py-1 text-text-input" />
                    </div>
                </div>
            </div>
            <hr className="border-gray-200" />

            {/* Respostas da entrevista */}
            {(item.tutorAnswers?.length ?? 0) > 0 && (
                <>
                    <div className="flex justify-between items-center pb-1 mb-2 border-b border-gray-600">
                        <h3 className="font-bold text-text-main uppercase">Respostas da Entrevista</h3>
                    </div>
                    <div className="gap-2 w-full text-sm grid grid-cols-2 mb-2">
                        {item.tutorAnswers.map(a => (
                            <div key={a.questionId} className="flex flex-col w-full">
                                <label className="ml-1 font-bold">{a.questionText}</label>
                                <input type="text" disabled value={a.answerText || 'Sem resposta'} className="mb-2 border border-border rounded px-2 py-1 text-text-input" />
                            </div>
                        ))}
                    </div>
                </>
            )}

            <div className="flex justify-between items-center pb-1 mb-2 border-b border-gray-600">
                <h3 className="font-bold text-text-main uppercase">Sobre a Entrevista</h3>
            </div>
            <div className="gap-2 w-full text-sm grid grid-cols-1">
                <div className="flex flex-col w-full">
                    <label className="ml-1 font-bold">Observações</label>
                    <textarea rows={3} disabled value={item.notes || 'Nenhuma observação informada'} className="mb-2 border border-border rounded px-2 py-1 text-text-input resize-none" />
                </div>
            </div>

            <div className="flex justify-between items-center pb-1 mb-2 border-b border-gray-600">
                <h3 className="font-bold text-text-main uppercase">Registros Associados</h3>
            </div>
            <div className="gap-2 w-full text-sm flex flex-wrap mb-2">
                <button
                    onClick={() => setShowTutorDrawer(true)}
                    className="bg-standard-blue text-white font-bold cursor-pointer px-4 py-2 rounded text-sm"
                >
                    Tutor
                </button>
            </div>
        </>
    );
}
