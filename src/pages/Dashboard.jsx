import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import api from "../services/api";
import Titulares from "../components/Titulares";
import NovoTitular from "../components/NovoTitular";
import Consentimentos from "../components/Consentimentos";

export default function Dashboard() {
  const { logout } = useAuth();
  const navigate = useNavigate();
  const [tab, setTab] = useState("dashboard");
  const [metrics, setMetrics] = useState({ titulares: 0, dados: 0, consentimentos: 0, aceitos: 0 });
  const [recentes, setRecentes] = useState([]);

  useEffect(() => {
    loadMetrics();
  }, []);

  const loadMetrics = async () => {
    try {
      const [t, d, c] = await Promise.all([
        api.get("/lgpd/titulares"),
        api.get("/lgpd/dados"),
        api.get("/lgpd/consentimentos"),
      ]);
      setMetrics({ titulares: t.data.length, dados: d.data.length, consentimentos: c.data.length, aceitos: c.data.filter(x => x.accepted).length });
      setRecentes(t.data.slice(0, 5));
    } catch {}
  };

  const handleLogout = () => { logout(); navigate("/"); };

  const navItems = [
    { id: "dashboard", label: "Dashboard" },
    { id: "titulares", label: "Titulares" },
    { id: "novo", label: "Novo titular" },
    { id: "consentimentos", label: "Consentimentos" },
  ];

  return (
    <div className="flex min-h-screen bg-gray-50">
      <aside className="w-48 bg-white border-r border-gray-200 flex flex-col p-4">
        <div className="text-base font-semibold text-gray-900 mb-6 pb-4 border-b border-gray-100">PrivGuard</div>
        <nav className="flex-1 space-y-1">
          {navItems.map(item => (
            <button key={item.id} onClick={() => setTab(item.id)} className={`w-full text-left px-3 py-2 rounded-lg text-sm transition ${tab === item.id ? "bg-gray-100 text-gray-900 font-medium" : "text-gray-500 hover:bg-gray-50"}`}>
              {item.label}
            </button>
          ))}
        </nav>
        <button onClick={handleLogout} className="text-left px-3 py-2 rounded-lg text-sm text-gray-400 hover:bg-gray-50">Sair</button>
      </aside>

      <main className="flex-1 p-6">
        {tab === "dashboard" && (
          <div>
            <h2 className="text-lg font-medium text-gray-900 mb-4">Dashboard</h2>
            <div className="grid grid-cols-4 gap-3 mb-6">
              {[
                { label: "Titulares", value: metrics.titulares },
                { label: "Dados pessoais", value: metrics.dados },
                { label: "Consentimentos", value: metrics.consentimentos },
                { label: "Aceitos", value: metrics.aceitos },
              ].map(m => (
                <div key={m.label} className="bg-white rounded-xl border border-gray-200 p-4">
                  <p className="text-xs text-gray-400 mb-1">{m.label}</p>
                  <p className="text-2xl font-medium text-gray-900">{m.value}</p>
                </div>
              ))}
            </div>
            <div className="bg-white rounded-xl border border-gray-200 p-4">
              <h3 className="text-sm font-medium text-gray-700 mb-3">Titulares recentes</h3>
              {recentes.length === 0 ? <p className="text-sm text-gray-400">Nenhum titular cadastrado</p> : (
                <table className="w-full text-sm">
                  <thead><tr className="text-left text-gray-400 text-xs border-b border-gray-100"><th className="pb-2">Nome</th><th className="pb-2">Email</th><th className="pb-2">CPF</th></tr></thead>
                  <tbody>{recentes.map(t => <tr key={t.id} className="border-b border-gray-50 last:border-0"><td className="py-2">{t.name}</td><td className="py-2 text-gray-500">{t.email}</td><td className="py-2 text-gray-500">{t.cpf}</td></tr>)}</tbody>
                </table>
              )}
            </div>
          </div>
        )}
        {tab === "titulares" && <Titulares />}
        {tab === "novo" && <NovoTitular onSuccess={() => setTab("titulares")} />}
        {tab === "consentimentos" && <Consentimentos />}
      </main>
    </div>
  );
}
