import { useEffect, useState } from "react";
import api from "../services/api";

export default function Titulares() {
  const [titulares, setTitulares] = useState([]);
  const [search, setSearch] = useState("");

  useEffect(() => { load(); }, []);

  const load = async (nome = "") => {
    try {
      const url = nome ? `/lgpd/titulares?nome=${encodeURIComponent(nome)}` : "/lgpd/titulares";
      const res = await api.get(url);
      setTitulares(res.data);
    } catch {}
  };

  const deletar = async (id) => {
    if (!confirm("Remover este titular?")) return;
    await api.delete(`/lgpd/titulares/${id}`);
    load();
  };

  return (
    <div>
      <div className="flex justify-between items-center mb-4">
        <h2 className="text-lg font-medium text-gray-900">Titulares</h2>
        <input className="border border-gray-200 rounded-lg px-3 py-1.5 text-sm focus:outline-none focus:border-gray-400 w-48" placeholder="Buscar por nome..." value={search} onChange={e => { setSearch(e.target.value); load(e.target.value); }} />
      </div>
      <div className="bg-white rounded-xl border border-gray-200">
        <table className="w-full text-sm">
          <thead><tr className="text-left text-gray-400 text-xs border-b border-gray-100"><th className="px-4 py-3">Nome</th><th className="px-4 py-3">Email</th><th className="px-4 py-3">CPF</th><th className="px-4 py-3">AÃ§Ãµes</th></tr></thead>
          <tbody>
            {titulares.length === 0 ? <tr><td colSpan="4" className="px-4 py-6 text-center text-gray-400">Nenhum titular encontrado</td></tr> :
              titulares.map(t => (
                <tr key={t.id} className="border-b border-gray-50 last:border-0 hover:bg-gray-50">
                  <td className="px-4 py-3">{t.name}</td>
                  <td className="px-4 py-3 text-gray-500">{t.email}</td>
                  <td className="px-4 py-3 text-gray-500">{t.cpf}</td>
                  <td className="px-4 py-3"><button onClick={() => deletar(t.id)} className="text-xs text-red-500 hover:underline">Remover</button></td>
                </tr>
              ))
            }
          </tbody>
        </table>
      </div>
    </div>
  );
}
