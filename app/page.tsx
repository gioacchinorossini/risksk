"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import dynamic from 'next/dynamic';

const MapComponent = dynamic(() => import('./components/MapComponent'), {
  ssr: false,
  loading: () => (
    <div className="w-full h-full flex items-center justify-center bg-slate-100 rounded-2xl border border-slate-200 animate-pulse">
      <div className="text-slate-400 text-sm font-medium tracking-wide">Loading Cartography...</div>
    </div>
  )
});

export default function Home() {
  const [user, setUser] = useState<any>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/auth/me")
      .then((res) => res.json())
      .then((data) => {
        if (data.user) setUser(data.user);
      })
      .finally(() => setLoading(false));
  }, []);

  const handleLogout = async () => {
    await fetch("/api/auth/logout", { method: "POST" });
    window.location.reload();
  };

  return (
    <div className="flex flex-col min-h-screen bg-slate-50 font-sans text-slate-900 selection:bg-cyan-500/30">
      <header className="px-8 py-6 border-b border-slate-200 flex items-center justify-between bg-white/70 backdrop-blur-md sticky top-0 z-50">
        <div className="flex items-center gap-3">
          <div className="w-8 h-8 rounded-lg bg-gradient-to-br from-cyan-400 to-blue-600 flex items-center justify-center shadow-lg shadow-cyan-500/20">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="w-4 h-4 text-white"><polygon points="3 6 9 3 15 6 21 3 21 18 15 21 9 18 3 21"></polygon><line x1="9" y1="3" x2="9" y2="18"></line><line x1="15" y1="6" x2="15" y2="21"></line></svg>
          </div>
          <h1 className="text-xl font-bold tracking-tight text-slate-900/90 bg-clip-text">GeoIntelligence</h1>
        </div>
        <nav className="text-sm font-medium text-slate-500 hidden sm:flex gap-8">
          <a href="#" className="hover:text-cyan-600 transition-colors">Dashboard</a>
          <a href="#" className="hover:text-cyan-600 transition-colors">Analytics</a>
          <a href="#" className="text-slate-900 font-semibold border-b-2 border-cyan-500 pb-1">Live Map</a>
        </nav>
        <div className="flex items-center gap-4">
          {!loading && (
            user ? (
              <div className="flex items-center gap-3 bg-slate-50 border border-slate-200 pl-3 pr-1 py-1 rounded-full shadow-sm hover:shadow-md transition-all">
                <span className="text-xs font-bold text-slate-600 px-1">{user.name}</span>
                <button 
                  onClick={handleLogout}
                  className="bg-white hover:bg-red-50 text-slate-400 hover:text-red-500 p-1.5 rounded-full border border-slate-100 transition-all shadow-sm"
                  title="Logout Session"
                >
                  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="w-3.5 h-3.5"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                </button>
              </div>
            ) : (
              <div className="flex items-center gap-2">
                <Link href="/login" className="text-xs font-bold text-slate-500 hover:text-cyan-600 px-3 py-1.5 transition-all">
                  Sign In
                </Link>
                <Link href="/register" className="text-xs font-bold bg-slate-900 text-white px-4 py-2 rounded-full hover:bg-cyan-600 shadow-lg shadow-slate-900/10 transition-all">
                  Register
                </Link>
              </div>
            )
          )}
        </div>
      </header>

      <main className="flex-1 flex flex-col items-center justify-center p-6 md:p-8 lg:p-12">
        <div className="w-full max-w-6xl h-[75vh] flex flex-col gap-6">
          <div className="flex justify-between items-end">
            <div>
              <h2 className="text-3xl font-semibold tracking-tight text-slate-900 mb-2">Global Overview</h2>
              <p className="text-slate-500 text-sm max-w-xl">
                Real-time interactive monitoring dashboard. Pan and zoom seamlessly across critical intelligence areas.
              </p>
            </div>
            <div className="hidden sm:flex items-center gap-2">
              <span className="flex h-2 w-2 relative">
                <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-cyan-400 opacity-75"></span>
                <span className="relative inline-flex rounded-full h-2 w-2 bg-cyan-500"></span>
              </span>
              <span className="text-xs text-slate-500 uppercase tracking-widest font-semibold">System Online</span>
            </div>
          </div>
          
          <div className="w-full flex-1 min-h-[500px] rounded-2xl relative p-[2px] bg-gradient-to-b from-slate-200 to-transparent shadow-2xl shadow-cyan-900/5">
            <MapComponent user={user} loading={loading} />
          </div>
        </div>
      </main>

      <footer className="py-6 text-center text-xs text-slate-400 border-t border-slate-200/50">
        &copy; {new Date().getFullYear()} GeoIntelligence Systems. All rights reserved. Built with Next.js & Leaflet.
      </footer>
    </div>
  );
}

