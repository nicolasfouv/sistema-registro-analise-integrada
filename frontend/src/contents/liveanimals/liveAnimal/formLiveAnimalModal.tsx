import React, { useState, useEffect } from "react";
import { ModalPortal } from "../../../components/modalPortal";
import {
    type GetAllLiveAnimalOutput,
    type GetFormOptionsAnimalOutput
} from "@sirai/shared-types";
import {
    getLiveAnimalFormOptions,
    createLiveAnimal,
    updateLiveAnimal
} from "../../../services/liveanimals/liveAnimalService";

interface LiveAnimalFormModalProps {
    liveAnimal?: GetAllLiveAnimalOutput;
    close: () => void;
    refresh: () => void;
}

export function LiveAnimalFormModal({ liveAnimal, close, refresh }: LiveAnimalFormModalProps) {
    const isEditing = !!liveAnimal;

    const [loading, setLoading] = useState(false);
    const [error, setError] = useState<string>('');
    const [options, setOptions] = useState<GetFormOptionsAnimalOutput | null>(null);

    const [outSampling, setOutSampling] = useState<boolean>(liveAnimal?.outSampling ?? false);

    const [code, setCode] = useState<string>(liveAnimal?.code ?? '');
    const [name, setName] = useState<string>(liveAnimal?.name ?? '');
    const [tutorId, setTutorId] = useState<number | ''>(liveAnimal?.tutorId ?? '');
    const [specieId, setSpecieId] = useState<number | ''>(liveAnimal?.specieId ?? '');
    const [genderId, setGenderId] = useState<number | ''>(liveAnimal?.genderId ?? '');
    const [birthDate, setBirthDate] = useState(liveAnimal?.birthDate ? liveAnimal.birthDate.split('T')[0] : '');
    const [age, setAge] = useState<string>(liveAnimal?.age ? 'real' : (liveAnimal?.birthDate ? 'estimated' : ''));
    const [active, setActive] = useState(liveAnimal?.active ?? true);
    const [animalPicture, setAnimalPicture] = useState<string>(liveAnimal?.animalPicture ?? '');
    const [cardLink, setCardLink] = useState<string>(liveAnimal?.cardLink ?? '');
    const [longitude, setLongitude] = useState<number | ''>(liveAnimal?.longitude ?? '');
    const [latitude, setLatitude] = useState<number | ''>(liveAnimal?.latitude ?? '');

    useEffect(() => {
        async function loadOptions() {
            try {
                const opts = await getLiveAnimalFormOptions();
                setOptions(opts);
            } catch (error) {
                console.error(error);
            }
        }
        loadOptions();
    }, []);

    async function handleSubmit(e: React.FormEvent) {
        e.preventDefault();
        setLoading(true);
        setError('');
        try {
            const data = {
                code: code,
                name: name || undefined,
                tutorId: Number(tutorId) || undefined,
                specieId: Number(specieId),
                genderId: Number(genderId),
                birthDate: birthDate || undefined,
                age: age ? (age === 'real' ? true : false) : undefined,
                active: Boolean(active),
                outSampling: Boolean(outSampling),
                animalPicture: animalPicture || undefined,
                cardLink: cardLink || undefined,
                longitude: longitude || undefined,
                latitude: latitude || undefined
            };
            if (isEditing && liveAnimal) {
                await updateLiveAnimal(liveAnimal.id, data);
            } else {
                await createLiveAnimal(data);
            }
            refresh();
            close();
        } catch (error: any) {
            setError(error.response?.data?.error || 'Erro ao salvar.');
        } finally {
            setLoading(false);
        }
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
                        {isEditing ? 'Editando Animal' : 'Novo Animal'}
                    </h2>

                    <form onSubmit={handleSubmit} className="w-full flex flex-col overflow-y-auto gap-4 mt-2 flex-1 min-h-0">
                        {/* Campos do Animal */}
                        <fieldset className="border border-border rounded p-4">
                            <legend className="text-sm font-bold text-standard-blue px-2">Dados Básicos</legend>
                            <div className="grid grid-cols-3 gap-4">
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Código</label>
                                    <input type="text" value={code} onChange={(e) => setCode(e.target.value)}
                                        className="border border-border rounded p-2 bg-white h-10" placeholder="Digite o código..." required />
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Espécie</label>
                                    <select value={specieId} onChange={(e) => setSpecieId(e.target.value ? Number(e.target.value) : '')} className="border border-border rounded p-2 bg-white h-10" required>
                                        <option value="">Selecione...</option>
                                        {options.species.map(s => (<option key={s.id} value={s.id}>{s.name}</option>))}
                                    </select>
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Gênero</label>
                                    <select value={genderId} onChange={(e) => setGenderId(e.target.value ? Number(e.target.value) : '')} className="border border-border rounded p-2 bg-white h-10" required>
                                        <option value="">Selecione...</option>
                                        {options.genders.map(g => (<option key={g.id} value={g.id}>{g.name}</option>))}
                                    </select>
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Ativo?</label>
                                    <select value={active ? 'true' : 'false'} onChange={(e) => setActive(e.target.value === 'true')} className="border border-border rounded p-2 bg-white h-10" required>
                                        <option value="true">Sim</option>
                                        <option value="false">Não</option>
                                    </select>
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Fora da Amostragem?</label>
                                    <select value={outSampling ? 'true' : 'false'} onChange={(e) => setOutSampling(e.target.value === 'true')} className="border border-border rounded p-2 bg-white h-10" required>
                                        <option value="true">Sim</option>
                                        <option value="false">Não</option>
                                    </select>
                                </div>
                            </div>
                        </fieldset>
                        <div className="grid grid-cols-2 gap-4">
                            <div className="flex flex-col">
                                <label className="text-sm font-bold mb-1 text-left">Nome (Opcional)</label>
                                <input type="text" value={name} onChange={(e) => setName(e.target.value)}
                                    className="border border-border rounded p-2 bg-white h-10" placeholder="Digite o nome do animal..." />
                            </div>
                            <div className="flex flex-col">
                                <label className="text-sm font-bold mb-1 text-left">Data de Nascimento (Opcional)</label>
                                <div className="flex gap-4">
                                    <select value={age} onChange={(e) => setAge(e.target.value)} className="border border-border rounded p-2 bg-white h-10 w-2/5" required={birthDate !== ''}>
                                        <option value="">Selecione...</option>
                                        <option value="real">Real</option>
                                        <option value="estimated">Estimada</option>
                                    </select>
                                    <input type="date" value={birthDate} onChange={(e) => setBirthDate(e.target.value)}
                                        className="border border-border rounded p-2 bg-white h-10 w-3/5" required={age !== ''} />
                                </div>
                            </div>

                            <div className="grid grid-cols-2 gap-4">
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Latitude (Opcional)</label>
                                    <input type="number" step="0.1" value={latitude ?? ''} onChange={(e) => setLatitude(e.target.value ? Number(e.target.value) : '')}
                                        className="border border-border rounded p-2 bg-white h-10" placeholder="Ex: 0,0" required={!!longitude} />
                                </div>
                                <div className="flex flex-col">
                                    <label className="text-sm font-bold mb-1 text-left">Longitude (Opcional)</label>
                                    <input type="number" step="0.1" value={longitude ?? ''} onChange={(e) => setLongitude(e.target.value ? Number(e.target.value) : '')}
                                        className="border border-border rounded p-2 bg-white h-10" placeholder="Ex: 0,0" required={!!latitude} />
                                </div>
                            </div>

                            <div className="flex flex-col">
                                <label className="text-sm font-bold mb-1 text-left">Tutor (Opcional)</label>
                                <select value={tutorId} onChange={(e) => setTutorId(e.target.value ? Number(e.target.value) : '')} className="border border-border rounded p-2 bg-white h-10">
                                    <option value="">Selecione...</option>
                                    {options.tutors.map(t => (<option key={t.id} value={t.id}>{t.name}</option>))}
                                </select>
                            </div>

                            <div className="flex flex-col col-span-2">
                                <label className="text-sm font-bold mb-1 text-left">Foto (Opcional)</label>
                                <input type="text" value={animalPicture} onChange={(e) => setAnimalPicture(e.target.value)}
                                    className="border border-border rounded p-2 bg-white h-10" placeholder="Digite o link da foto do animal..." />
                            </div>
                            <div className="flex flex-col col-span-2">
                                <label className="text-sm font-bold mb-1 text-left">Carteirinha (Opcional)</label>
                                <input type="text" value={cardLink} onChange={(e) => setCardLink(e.target.value)}
                                    className="border border-border rounded p-2 bg-white h-10" placeholder="Digite o link da carteirinha..." />
                            </div>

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