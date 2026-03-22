import { useEffect, useState } from "react";
import api from "../services/api";

export default function Consentimentos() {
  const [consentimentos, setConsentimentos] = useState([]);
  const [filtro, setFiltro] = useState("");

  useEffect(() => { load(); }, []);

  const load = async (aceito = "") => {
    try {
      const url = aceito !== "" ? `/lgpd/consentimentos?aceito=${aceito}` : "/lgpd/consentimentos";
      const res = await api.get(url);
      setConsentimentos(res.data);
    } catch {}
  };

  return (
    <div>
      <div className="flex justify-between items-center mb-4">
        <h2 className="text-lg font-medium text-gray-900">Consentimentos</h2>
        <select className="border border-gray-200 rounded-lg px-3 py-1.5 text-sm focus:outline-none" value={filtro} onChange={e => { setFiltro(e.target.value); load(e.target.value); }}>
          <option value="">Todos</option>
          <option value="true">Aceitos</option>
          <option value="false">Recusados</option>
        </select>
      </div>
      <div className="bg-white rounded-xl border border-gray-200 divide-y divide-gray-50">
        {consentimentos.length === 0 ? <p className="px-4 py-6 text-center text-sm text-gray-400">Nenhum consentimento encontrado</p> :
          consentimentos.map(c => (
            <div key={c.id} className="flex justify-between items-center px-4 py-3">
              <div>
                <p className="text-sm font-medium text-gray-900">{c.purpose}</p>
                <p className="text-xs text-gray-400">Titular #{c.owner_id} Â· {new Date(c.date).toLocaleDateString("pt-BR")}</p>
              </div>
              <span className={`text-xs px-2 py-1 rounded-full font-medium ${c.accepted ? "bg-green-50 text-green-700" : "bg-red-50 text-red-600"}`}>{c.accepted ? "Aceito" : "Recusado"}</span>
            </div>
          ))
        }
      </div>
    </div>
  );
}
