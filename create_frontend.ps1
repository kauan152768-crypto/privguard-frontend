$tailwind_config = @'
/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,jsx}"],
  theme: { extend: {} },
  plugins: [],
}
'@
Set-Content -Path "tailwind.config.js" -Value $tailwind_config -Encoding UTF8

$index_css = @'
@tailwind base;
@tailwind components;
@tailwind utilities;
'@
Set-Content -Path "src/index.css" -Value $index_css -Encoding UTF8

$api = @'
import axios from "axios";

const api = axios.create({
  baseURL: "https://privguard-api-1.onrender.com",
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem("token");
  if (token) config.headers.Authorization = `Bearer ${token}`;
  return config;
});

export default api;
'@
New-Item -ItemType Directory -Force -Path "src/services" | Out-Null
Set-Content -Path "src/services/api.js" -Value $api -Encoding UTF8

$auth_context = @'
import { createContext, useContext, useState } from "react";

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [token, setToken] = useState(localStorage.getItem("token") || "");

  const login = (t) => {
    localStorage.setItem("token", t);
    setToken(t);
  };

  const logout = () => {
    localStorage.removeItem("token");
    setToken("");
  };

  return (
    <AuthContext.Provider value={{ token, login, logout, isAuth: !!token }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);
'@
New-Item -ItemType Directory -Force -Path "src/context" | Out-Null
Set-Content -Path "src/context/AuthContext.jsx" -Value $auth_context -Encoding UTF8

$login_page = @'
import { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import api from "../services/api";

export default function Login() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const { login } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError("");
    try {
      const res = await api.post(`/login?email=${encodeURIComponent(email)}&password=${encodeURIComponent(password)}`);
      login(res.data.access_token);
      navigate("/dashboard");
    } catch {
      setError("Email ou senha inválidos");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gray-50 flex items-center justify-center p-4">
      <div className="w-full max-w-sm">
        <h1 className="text-2xl font-semibold text-gray-900 mb-1">PrivGuard</h1>
        <p className="text-sm text-gray-500 mb-6">Gestão de dados pessoais LGPD</p>
        <div className="bg-white rounded-xl border border-gray-200 p-6">
          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="text-sm text-gray-600 block mb-1">Email</label>
              <input className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" type="email" value={email} onChange={e => setEmail(e.target.value)} placeholder="seu@email.com" required />
            </div>
            <div>
              <label className="text-sm text-gray-600 block mb-1">Senha</label>
              <input className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" type="password" value={password} onChange={e => setPassword(e.target.value)} placeholder="••••••••" required />
            </div>
            {error && <p className="text-red-500 text-sm">{error}</p>}
            <button className="w-full bg-gray-900 text-white rounded-lg py-2 text-sm font-medium hover:bg-gray-700 transition" disabled={loading}>
              {loading ? "Entrando..." : "Entrar"}
            </button>
          </form>
          <p className="text-center text-sm text-gray-500 mt-4">
            Sem conta? <Link to="/register" className="text-gray-900 underline">Criar conta</Link>
          </p>
        </div>
      </div>
    </div>
  );
}
'@
New-Item -ItemType Directory -Force -Path "src/pages" | Out-Null
Set-Content -Path "src/pages/Login.jsx" -Value $login_page -Encoding UTF8

$register_page = @'
import { useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import api from "../services/api";

export default function Register() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [success, setSuccess] = useState(false);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError("");
    try {
      await api.post(`/signup?email=${encodeURIComponent(email)}&password=${encodeURIComponent(password)}`);
      setSuccess(true);
      setTimeout(() => navigate("/"), 1500);
    } catch (err) {
      setError(err.response?.data?.detail || "Erro ao criar conta");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gray-50 flex items-center justify-center p-4">
      <div className="w-full max-w-sm">
        <h1 className="text-2xl font-semibold text-gray-900 mb-1">PrivGuard</h1>
        <p className="text-sm text-gray-500 mb-6">Crie sua conta</p>
        <div className="bg-white rounded-xl border border-gray-200 p-6">
          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="text-sm text-gray-600 block mb-1">Email</label>
              <input className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" type="email" value={email} onChange={e => setEmail(e.target.value)} placeholder="seu@email.com" required />
            </div>
            <div>
              <label className="text-sm text-gray-600 block mb-1">Senha</label>
              <input className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" type="password" value={password} onChange={e => setPassword(e.target.value)} placeholder="mínimo 6 caracteres" required />
            </div>
            {error && <p className="text-red-500 text-sm">{error}</p>}
            {success && <p className="text-green-600 text-sm">Conta criada! Redirecionando...</p>}
            <button className="w-full bg-gray-900 text-white rounded-lg py-2 text-sm font-medium hover:bg-gray-700 transition" disabled={loading}>
              {loading ? "Criando..." : "Criar conta"}
            </button>
          </form>
          <p className="text-center text-sm text-gray-500 mt-4">
            Já tem conta? <Link to="/" className="text-gray-900 underline">Entrar</Link>
          </p>
        </div>
      </div>
    </div>
  );
}
'@
Set-Content -Path "src/pages/Register.jsx" -Value $register_page -Encoding UTF8

$dashboard_page = @'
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
'@
Set-Content -Path "src/pages/Dashboard.jsx" -Value $dashboard_page -Encoding UTF8

$titulares_comp = @'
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
          <thead><tr className="text-left text-gray-400 text-xs border-b border-gray-100"><th className="px-4 py-3">Nome</th><th className="px-4 py-3">Email</th><th className="px-4 py-3">CPF</th><th className="px-4 py-3">Ações</th></tr></thead>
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
'@
New-Item -ItemType Directory -Force -Path "src/components" | Out-Null
Set-Content -Path "src/components/Titulares.jsx" -Value $titulares_comp -Encoding UTF8

$novo_titular_comp = @'
import { useState } from "react";
import api from "../services/api";

export default function NovoTitular({ onSuccess }) {
  const [form, setForm] = useState({ name: "", email: "", cpf: "", phone: "" });
  const [success, setSuccess] = useState(false);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const handleChange = e => setForm({ ...form, [e.target.name]: e.target.value });

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError("");
    try {
      await api.post("/lgpd/titulares", form);
      setSuccess(true);
      setForm({ name: "", email: "", cpf: "", phone: "" });
      setTimeout(() => { setSuccess(false); onSuccess && onSuccess(); }, 1500);
    } catch (err) {
      setError(err.response?.data?.detail || "Erro ao cadastrar");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div>
      <h2 className="text-lg font-medium text-gray-900 mb-4">Novo titular</h2>
      <div className="bg-white rounded-xl border border-gray-200 p-6 max-w-lg">
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <div><label className="text-sm text-gray-600 block mb-1">Nome completo</label><input name="name" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" value={form.name} onChange={handleChange} placeholder="João Silva" required /></div>
            <div><label className="text-sm text-gray-600 block mb-1">CPF</label><input name="cpf" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" value={form.cpf} onChange={handleChange} placeholder="000.000.000-00" required /></div>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div><label className="text-sm text-gray-600 block mb-1">Email</label><input name="email" type="email" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" value={form.email} onChange={handleChange} placeholder="joao@email.com" required /></div>
            <div><label className="text-sm text-gray-600 block mb-1">Telefone</label><input name="phone" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" value={form.phone} onChange={handleChange} placeholder="(11) 99999-9999" /></div>
          </div>
          {error && <p className="text-red-500 text-sm">{error}</p>}
          {success && <p className="text-green-600 text-sm">Titular cadastrado com sucesso!</p>}
          <button className="bg-gray-900 text-white rounded-lg px-4 py-2 text-sm font-medium hover:bg-gray-700 transition" disabled={loading}>{loading ? "Cadastrando..." : "Cadastrar titular"}</button>
        </form>
      </div>
    </div>
  );
}
'@
Set-Content -Path "src/components/NovoTitular.jsx" -Value $novo_titular_comp -Encoding UTF8

$consentimentos_comp = @'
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
                <p className="text-xs text-gray-400">Titular #{c.owner_id} · {new Date(c.date).toLocaleDateString("pt-BR")}</p>
              </div>
              <span className={`text-xs px-2 py-1 rounded-full font-medium ${c.accepted ? "bg-green-50 text-green-700" : "bg-red-50 text-red-600"}`}>{c.accepted ? "Aceito" : "Recusado"}</span>
            </div>
          ))
        }
      </div>
    </div>
  );
}
'@
Set-Content -Path "src/components/Consentimentos.jsx" -Value $consentimentos_comp -Encoding UTF8

$app_jsx = @'
import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import { AuthProvider, useAuth } from "./context/AuthContext";
import Login from "./pages/Login";
import Register from "./pages/Register";
import Dashboard from "./pages/Dashboard";

function PrivateRoute({ children }) {
  const { isAuth } = useAuth();
  return isAuth ? children : <Navigate to="/" />;
}

export default function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/" element={<Login />} />
          <Route path="/register" element={<Register />} />
          <Route path="/dashboard" element={<PrivateRoute><Dashboard /></PrivateRoute>} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}
'@
Set-Content -Path "src/App.jsx" -Value $app_jsx -Encoding UTF8

$main_jsx = @'
import { StrictMode } from "react"
import { createRoot } from "react-dom/client"
import "./index.css"
import App from "./App.jsx"

createRoot(document.getElementById("root")).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
'@
Set-Content -Path "src/main.jsx" -Value $main_jsx -Encoding UTF8

Write-Host "Todos os arquivos criados com sucesso!"
