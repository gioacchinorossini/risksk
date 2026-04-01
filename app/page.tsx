"use client";

import dynamic from 'next/dynamic';

const MapComponent = dynamic(() => import('./components/MapComponent'), {
  ssr: false,
  loading: () => (
    <div className="w-full h-full flex items-center justify-center bg-zinc-900 rounded-2xl border border-white/5 animate-pulse">
      <div className="text-white/50 text-sm font-medium tracking-wide">Loading Cartography...</div>
    </div>
  )
});

export default function Home() {
  return (
    <div className="flex flex-col min-h-screen bg-black font-sans text-zinc-50 selection:bg-cyan-500/30">
      <header className="px-8 py-6 border-b border-white/10 flex items-center justify-between bg-black/50 backdrop-blur-md sticky top-0 z-50">
        <div className="flex items-center gap-3">
          <div className="w-8 h-8 rounded-lg bg-gradient-to-br from-cyan-400 to-blue-600 flex items-center justify-center shadow-lg shadow-cyan-500/20">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="w-4 h-4 text-white"><polygon points="3 6 9 3 15 6 21 3 21 18 15 21 9 18 3 21"></polygon><line x1="9" y1="3" x2="9" y2="18"></line><line x1="15" y1="6" x2="15" y2="21"></line></svg>
          </div>
          <h1 className="text-xl font-bold tracking-tight text-white/90 bg-clip-text">GeoIntelligence</h1>
        </div>
        <nav className="text-sm font-medium text-zinc-400 hidden sm:flex gap-8">
          <a href="#" className="hover:text-cyan-400 transition-colors">Dashboard</a>
          <a href="#" className="hover:text-cyan-400 transition-colors">Analytics</a>
          <a href="#" className="text-white font-semibold">Live Map</a>
        </nav>
      </header>

      <main className="flex-1 flex flex-col items-center justify-center p-6 md:p-8 lg:p-12">
        <div className="w-full max-w-6xl h-[75vh] flex flex-col gap-6">
          <div className="flex justify-between items-end">
            <div>
              <h2 className="text-3xl font-semibold tracking-tight text-white mb-2">Global Overview</h2>
              <p className="text-zinc-400 text-sm max-w-xl">
                Real-time interactive monitoring dashboard. Pan and zoom seamlessly across critical intelligence areas.
              </p>
            </div>
            <div className="hidden sm:flex items-center gap-2">
              <span className="flex h-2 w-2 relative">
                <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-cyan-400 opacity-75"></span>
                <span className="relative inline-flex rounded-full h-2 w-2 bg-cyan-500"></span>
              </span>
              <span className="text-xs text-zinc-400 uppercase tracking-widest font-semibold">System Online</span>
            </div>
          </div>
          
          <div className="w-full flex-1 min-h-[500px] rounded-2xl relative p-[2px] bg-gradient-to-b from-white/10 to-transparent shadow-2xl shadow-cyan-900/10">
            <MapComponent />
          </div>
        </div>
      </main>

      <footer className="py-6 text-center text-xs text-zinc-600 border-t border-white/5">
        &copy; {new Date().getFullYear()} GeoIntelligence Systems. All rights reserved. Built with Next.js & Leaflet.
      </footer>
    </div>
  );
}
