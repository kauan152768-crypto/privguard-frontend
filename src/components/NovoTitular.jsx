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
            <div><label className="text-sm text-gray-600 block mb-1">Nome completo</label><input name="name" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-gray-400" value={form.name} onChange={handleChange} placeholder="JoÃ£o Silva" required /></div>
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
