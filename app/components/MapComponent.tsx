"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { MapContainer, TileLayer, Marker, Popup, ZoomControl, useMap, Circle, Polygon } from "react-leaflet";
import "leaflet/dist/leaflet.css";
import L from "leaflet";

// --- Helper Components ---

function RecenterMap({ center }: { center: [number, number] }) {
  const map = useMap();
  useEffect(() => {
    const currentZoom = map.getZoom();
    map.flyTo(center, Math.max(currentZoom, 13), { duration: 1.5 });
  }, [center, map]);
  return null;
}


function HUD({ userCount, alertCount }: { userCount: number; alertCount: number }) {
  return (
    <div className="absolute top-6 right-6 z-10 flex gap-3 pointer-events-none">
      <div className="bg-white/80 backdrop-blur-md px-4 py-2.5 rounded-2xl shadow-xl border border-white/50 flex items-center gap-3 animate-in fade-in slide-in-from-right-4">
        <div className="w-8 h-8 rounded-full bg-cyan-100 flex items-center justify-center text-cyan-600">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="w-4 h-4"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
        </div>
        <div>
          <p className="text-[10px] font-bold text-slate-400 uppercase tracking-widest leading-none mb-1">Network</p>
          <p className="text-sm font-black text-slate-800 leading-none">{userCount} Active</p>
        </div>
      </div>
      <div className="bg-slate-900/90 backdrop-blur-md px-4 py-2.5 rounded-2xl shadow-xl border border-slate-800 flex items-center gap-3 animate-in fade-in slide-in-from-right-4 duration-500">
        <div className="w-8 h-8 rounded-full bg-red-500 flex items-center justify-center text-white">
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="w-4 h-4"><path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/></svg>
        </div>
        <div>
          <p className="text-[10px] font-bold text-slate-500 uppercase tracking-widest leading-none mb-1">Alerts</p>
          <p className="text-sm font-black text-white leading-none">{alertCount} Priority</p>
        </div>
      </div>
    </div>
  );
}

function Legend() {
  return (
    <div className="absolute bottom-6 right-6 z-10 bg-white/80 backdrop-blur-xl p-4 rounded-2xl shadow-2xl border border-white/50 text-xs space-y-4 min-w-[200px] animate-in fade-in slide-in-from-bottom-4">
      <div className="flex items-center justify-between border-b border-slate-200/50 pb-2">
        <span className="font-black text-slate-800 uppercase tracking-tighter text-sm">Cartography</span>
        <div className="w-2 h-2 rounded-full bg-green-500 animate-pulse"></div>
      </div>
      
      <div className="space-y-3">
        <div className="grid grid-cols-2 gap-2">
          <div className="flex flex-col gap-1">
            <div className="h-1 w-full bg-red-500 rounded-full"></div>
            <span className="text-[10px] font-bold text-slate-500">High Risk</span>
          </div>
          <div className="flex flex-col gap-1">
            <div className="h-1 w-full bg-orange-500 rounded-full"></div>
            <span className="text-[10px] font-bold text-slate-500">Alert Zone</span>
          </div>
        </div>

        <div className="space-y-2.5 pt-1">
          <div className="flex items-center gap-3">
            <div className="w-6 h-6 bg-emerald-500 rounded-lg flex items-center justify-center text-white shadow-md shadow-emerald-500/20">
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="w-3.5 h-3.5"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path></svg>
            </div>
            <span className="font-semibold text-slate-700">Shelters</span>
          </div>
          <div className="flex items-center gap-3">
            <div className="w-6 h-6 bg-orange-500 rounded-lg flex items-center justify-center text-white shadow-md shadow-orange-500/20">
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="w-3.5 h-3.5"><path d="M3 21h18"></path><path d="M6 21V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v17"></path></svg>
            </div>
            <span className="font-semibold text-slate-700">Institutional</span>
          </div>
          <div className="flex items-center gap-3">
            <div className="relative w-6 h-6 flex items-center justify-center">
              <div className="absolute w-full h-full bg-cyan-400 rounded-full animate-ping opacity-30"></div>
              <div className="relative w-2.5 h-2.5 bg-cyan-600 rounded-full border-2 border-white shadow-lg"></div>
            </div>
            <span className="font-semibold text-slate-700">Real-time Location</span>
          </div>
        </div>
      </div>
    </div>
  );
}

function Sidebar({ isOpen, searchQuery, setSearchQuery, onResultClick, placeResults, user, loading }: { 
  isOpen: boolean; 
  searchQuery: string; 
  setSearchQuery: (val: string) => void; 
  onResultClick: (pos: [number, number]) => void;
  placeResults: any[];
  user: any;
  loading: boolean;
}) {
  const filtered = [
    ...landmarks.map(l => ({ ...l, iconType: 'landmark' })),
    ...governmentFacilities.map(g => ({ ...g, title: g.name, iconType: 'gov' })),
    ...evacuationCenters.map(e => ({ ...e, title: e.name, iconType: 'evac' })),
    ...placeResults
  ].filter(item => 
    item.title?.toLowerCase().includes(searchQuery.toLowerCase()) || item.iconType === 'place'
  );


  return (
    <aside className={`${isOpen ? 'w-80 opacity-100' : 'w-0 opacity-0'} h-full bg-white/70 backdrop-blur-xl border-r border-slate-200 flex flex-col overflow-hidden transition-all duration-300 ease-in-out z-20`}>
      <div className="p-6 w-80 h-full overflow-y-auto custom-scrollbar">
        {/* Search Input */}
        <div className="mb-6 relative group">
          <div className="absolute inset-y-0 left-3 flex items-center pointer-events-none text-slate-400 group-focus-within:text-cyan-500 transition-colors">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="w-4 h-4"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
          </div>
          <input 
            type="text"
            placeholder="Search resources..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full bg-slate-100/50 border border-slate-200 rounded-xl py-2 pl-10 pr-4 text-xs focus:outline-none focus:ring-2 focus:ring-cyan-500/20 focus:border-cyan-500 transition-all placeholder:text-slate-400 font-medium"
          />
        </div>

        {searchQuery && (
          <div className="mb-8 p-1 bg-cyan-50/50 rounded-xl border border-cyan-100/50">
            <h3 className="text-[10px] font-bold text-cyan-700 uppercase tracking-widest mb-2 px-2 pt-1">Search Results</h3>
            <div className="max-h-60 overflow-y-auto space-y-1">
              {filtered.length > 0 ? filtered.map((item) => (
                <button
                  key={item.id}
                  onClick={() => onResultClick(item.position)}
                  className="w-full text-left p-2 hover:bg-white rounded-lg transition-colors flex items-center gap-3 group"
                >
                  <div className={`w-1.5 h-1.5 rounded-full ${
                    item.iconType === 'evac' ? 'bg-emerald-500' : 
                    item.iconType === 'gov' ? 'bg-orange-500' : 
                    item.iconType === 'landmark' ? 'bg-blue-500' : 'bg-blue-400'
                  }`}></div>

                  <div className="flex-1 min-w-0">
                    <p className="text-xs font-bold text-slate-800 truncate group-hover:text-cyan-600 transition-colors">{item.title}</p>
                    <p className="text-[9px] text-slate-500 truncate capitalize">{item.iconType}</p>
                  </div>
                </button>
              )) : (
                <p className="text-[10px] text-slate-400 p-2 italic text-center">No matches found</p>
              )}
            </div>
          </div>
        )}

        <div className="mb-8">


          <h3 className="text-xs font-bold text-slate-400 uppercase tracking-widest mb-4">System Status</h3>
          <div className="grid grid-cols-1 gap-3">
            <div className="p-3 bg-red-50 rounded-xl border border-red-100">
              <div className="text-xs text-red-600 font-semibold mb-1">Active Reports</div>
              <div className="text-2xl font-bold text-red-700">3</div>
            </div>
            <div className="p-3 bg-emerald-50 rounded-xl border border-emerald-100">
              <div className="text-xs text-emerald-600 font-semibold mb-1">Safe Shelters</div>
              <div className="text-2xl font-bold text-emerald-700">4</div>
            </div>
          </div>
        </div>

        <div className="mb-8">
          <h3 className="text-xs font-bold text-slate-400 uppercase tracking-widest mb-4">Map Layers</h3>
          <ul className="space-y-4">
            <li className="flex items-center gap-3 text-sm text-slate-600 font-medium hover:text-cyan-600 cursor-pointer transition-colors">
              <div className="w-2 h-2 rounded-full bg-red-500"></div>
              Volcano Monitoring
            </li>
            <li className="flex items-center gap-3 text-sm text-slate-600 font-medium hover:text-cyan-600 cursor-pointer transition-colors">
              <div className="w-2 h-2 rounded-full bg-cyan-500"></div>
              Coastal Flooding
            </li>
            <li className="flex items-center gap-3 text-sm text-slate-600 font-medium hover:text-cyan-600 cursor-pointer transition-colors">
              <div className="w-2 h-2 rounded-full bg-emerald-500"></div>
              Evacuation Points
            </li>
            <li className="flex items-center gap-3 text-sm text-slate-600 font-medium hover:text-cyan-600 cursor-pointer transition-colors">
              <div className="w-2 h-2 rounded-full bg-orange-500"></div>
              Gov. Facilities
            </li>
          </ul>
        </div>

        <div className="mb-8">
          <h3 className="text-xs font-bold text-slate-400 uppercase tracking-widest mb-4">Recent Activity</h3>
          <div className="space-y-4">
            <div className="flex gap-3">
              <div className="mt-1 w-1.5 h-1.5 bg-orange-500 rounded-full shrink-0"></div>
              <div>
                <p className="text-xs font-bold text-slate-800">Mayon Activity Monitor</p>
                <p className="text-[10px] text-slate-500">Increased activity detected within designated zone.</p>
              </div>
            </div>
            <div className="flex gap-3">
              <div className="mt-1 w-1.5 h-1.5 bg-cyan-500 rounded-full shrink-0"></div>
              <div>
                <p className="text-xs font-bold text-slate-800">Sea Level Warning</p>
                <p className="text-[10px] text-slate-500">High tide alert for Bacolod Coastal Road (Talisay border).</p>
              </div>
            </div>
            <div className="flex gap-3">
              <div className="mt-1 w-1.5 h-1.5 bg-emerald-500 rounded-full shrink-0"></div>
              <div>
                <p className="text-xs font-bold text-slate-800">New Shelter Sync</p>
                <p className="text-[10px] text-slate-500">Bacolod BAYS Center is now officially online for intake.</p>
              </div>
            </div>
          </div>
        </div>

        <div className="mt-8 border-t border-slate-100 pt-8">

          {!loading && !user ? (
            <div className="p-4 bg-cyan-600 rounded-2xl text-white shadow-xl shadow-cyan-500/20 group hover:bg-cyan-500 transition-all">
              <div className="text-[10px] text-cyan-200 uppercase tracking-widest font-bold mb-2">Restricted Area</div>
              <div className="text-sm font-semibold mb-3 tracking-tight">Login to access full features.</div>
              <Link href="/login" className="flex items-center justify-center gap-2 w-full bg-white text-cyan-600 py-2 rounded-xl text-xs font-bold hover:bg-slate-50 transition-colors">
                Sign In
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="w-3.5 h-3.5"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
              </Link>
            </div>
          ) : (
            <div className="p-4 bg-slate-900 rounded-2xl text-white shadow-xl">
              <div className="text-[10px] text-slate-400 uppercase tracking-widest font-bold mb-2">Dashboard Status</div>
              <div className="text-sm font-semibold mb-1 italic">{user?.name ? `${user.name.split(' ')[0]}'s Workspace` : 'Regional Overview'}</div>
              <div className="text-xs text-slate-500 flex items-center gap-1.5 leading-none">
                <span className={`w-1.5 h-1.5 ${user ? 'bg-green-500 animate-pulse' : 'bg-orange-500'} rounded-full`}></span>
                {user ? 'Session Active' : 'Public Access'}
              </div>
            </div>
          )}
        </div>
      </div>
    </aside>
  );
}


// --- Icons ---

const DefaultIcon = L.divIcon({
  html: `<div class="w-8 h-8 flex items-center justify-center bg-blue-500 rounded-full border-2 border-white shadow-lg text-white">
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" class="w-4 h-4"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
  </div>`,
  className: "custom-div-icon",
  iconSize: [32, 32],
  iconAnchor: [16, 32],
  popupAnchor: [0, -32],
});

const EvacIcon = L.divIcon({
  html: `<div class="w-8 h-8 flex items-center justify-center bg-emerald-500 rounded-lg border-2 border-white shadow-lg text-white">
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" class="w-4 h-4"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg>
  </div>`,
  className: "custom-div-icon",
  iconSize: [32, 32],
  iconAnchor: [16, 32],
  popupAnchor: [0, -32],
});

const GovIcon = L.divIcon({
  html: `<div class="w-8 h-8 flex items-center justify-center bg-orange-500 rounded-md border-2 border-white shadow-lg text-white">
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" class="w-4 h-4"><path d="M3 21h18"></path><path d="M3 7v1a3 3 0 0 0 6 0V7m6 0v1a3 3 0 0 0 6 0V7M6 21V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v17"></path></svg>
  </div>`,
  className: "custom-div-icon",
  iconSize: [32, 32],
  iconAnchor: [16, 32],
  popupAnchor: [0, -32],
});

const UserIcon = L.divIcon({
  html: `<div class="relative flex items-center justify-center w-6 h-6">
    <div class="absolute w-full h-full bg-cyan-400 rounded-full animate-ping opacity-40"></div>
    <div class="relative w-3 h-3 bg-cyan-500 rounded-full border-2 border-white shadow-md"></div>
  </div>`,
  className: "custom-div-icon",
  iconSize: [24, 24],
  iconAnchor: [12, 12],
  popupAnchor: [0, -12],
});

// --- Data ---

const governmentFacilities = [
  { id: "bcgc", position: [10.6622, 122.9754] as [number, number], name: "Bacolod City Gov Center", type: "Admin Hub" },
  { id: "prov-capitol", position: [10.6784, 122.9515] as [number, number], name: "Provincial Capitol", type: "Provincial Seat" },
  { id: "malacanang", position: [14.5936, 120.9934] as [number, number], name: "Malacañang Palace", type: "National Gov" }
];

const evacuationCenters = [
  { id: "bacolod-high", position: [10.6622, 122.9515] as [number, number], name: "Bacolod City Nat'l HS", type: "School Shelter" },
  { id: "panaad", position: [10.6384, 122.9642] as [number, number], name: "Panaad Stadium", type: "Regional Shelter" },
  { id: "red-cross", position: [14.5888, 121.0333] as [number, number], name: "Red Cross HQ", type: "logistics Hub" }
];

const hazardZones = [
  { id: "taal", type: "circle", center: [14.0113, 120.9977] as [number, number], radius: 7000, color: "#ef4444", title: "Taal Risk" },
  { id: "mayon", type: "circle", center: [13.2548, 123.6851] as [number, number], radius: 6000, color: "#f97316", title: "Mayon Alert" },
  { id: "flood", type: "polygon", positions: [[10.665, 122.938], [10.675, 122.935], [10.680, 122.945], [10.670, 122.950]] as [number, number][], color: "#06b6d4", title: "Coastal Flood" }
];

const landmarks = [
  { id: "rizal", position: [14.5826, 120.9787] as [number, number], title: "Rizal Park", desc: "Manila City Park" },
  { id: "chocolate", position: [9.9167, 124.1667] as [number, number], title: "Chocolate Hills", desc: "Bohol Geology" },
  { id: "ruins", position: [10.7088, 122.9818] as [number, number], title: "The Ruins", desc: "Talisay Landmark" }
];

// --- Main component ---

export default function MapComponent({ user, loading }: { user: any, loading: boolean }) {
  const [mounted, setMounted] = useState(false);
  const [userLocation, setUserLocation] = useState<[number, number] | null>(null);
  const [isLocating, setIsLocating] = useState(false);
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [searchQuery, setSearchQuery] = useState("");
  const [placeResults, setPlaceResults] = useState<any[]>([]);
  const [mapTarget, setMapTarget] = useState<[number, number] | null>(null);

  useEffect(() => {
    setMounted(true);
    handleGetLocation();
  }, []);

  // Debounced Place Search (Nominatim API)
  useEffect(() => {
    const timer = setTimeout(async () => {
      if (searchQuery.length > 2) {
        try {
          const res = await fetch(`https://nominatim.openstreetmap.org/search?format=json&q=${encodeURIComponent(searchQuery)}&countrycodes=ph&limit=5`);
          const data = await res.json();
          setPlaceResults(data.map((p: any) => ({
            id: p.place_id,
            title: p.display_name.split(',')[0],
            desc: p.display_name,
            position: [parseFloat(p.lat), parseFloat(p.lon)] as [number, number],
            iconType: 'place'
          })));
        } catch (err) {
          console.error("Search Error:", err);
        }
      } else {
        setPlaceResults([]);
      }
    }, 600);
    return () => clearTimeout(timer);
  }, [searchQuery]);

  const handleResultClick = (pos: [number, number]) => {
    setMapTarget(pos);
    setSearchQuery("");
  };


  const handleGetLocation = () => {
    if (!navigator.geolocation) return;
    setIsLocating(true);
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        const p: [number, number] = [pos.coords.latitude, pos.coords.longitude];
        setUserLocation(p);
        setMapTarget(p);
        setIsLocating(false);
      },
      () => setIsLocating(false),
      { enableHighAccuracy: true }
    );
  };

  if (!mounted) return null;

  return (
    <div className="w-full h-full flex flex-row rounded-2xl overflow-hidden border border-slate-200 bg-white">
      <Sidebar 
        isOpen={sidebarOpen} 
        searchQuery={searchQuery} 
        setSearchQuery={setSearchQuery} 
        onResultClick={handleResultClick}
        placeResults={placeResults}
        user={user}
        loading={loading}
      />


      <div className="flex-1 relative">

        {/* Sidebar Toggle Button */}
        <button
          onClick={() => setSidebarOpen(!sidebarOpen)}
          className={`absolute top-6 left-6 z-20 flex items-center justify-center w-10 h-10 bg-white rounded-xl shadow-lg border border-slate-100 text-slate-500 hover:text-cyan-600 transition-all ${sidebarOpen ? 'bg-slate-50' : ''}`}
        >
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className={`w-5 h-5 transition-transform duration-300 ${sidebarOpen ? 'rotate-180' : ''}`}>
            <polyline points="9 18 15 12 9 6"></polyline>
          </svg>
        </button>

        <MapContainer

          center={[12.8797, 121.7740]}
          zoom={6}
          minZoom={6}
          maxBounds={[[4.0, 114.0], [21.5, 128.0]]}
          maxBoundsViscosity={1.0}
          zoomControl={false}
          className="w-full h-full z-0"
          style={{ filter: 'saturate(1.2) contrast(1.1)' }}
        >
          <TileLayer url="https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png" />
          <ZoomControl position="bottomright" />
          {mapTarget && <RecenterMap center={mapTarget} />}


          {hazardZones.map((zone: any) => (
            zone.type === "circle" ? (
              <Circle key={zone.id} center={zone.center} radius={zone.radius} pathOptions={{ color: zone.color, fillColor: zone.color, fillOpacity: 0.3 }}>
                <Popup>
                  <div className="p-1">
                    <h3 className="text-sm font-bold text-slate-900 mb-1">{zone.title}</h3>
                    <p className="text-xs text-slate-600 leading-relaxed font-medium">Monitoring Active</p>
                  </div>
                </Popup>
              </Circle>
            ) : (
              <Polygon key={zone.id} positions={zone.positions} pathOptions={{ color: zone.color, fillColor: zone.color, fillOpacity: 0.2 }}>
                <Popup>
                  <div className="p-1">
                    <h3 className="text-sm font-bold text-slate-900 mb-1">{zone.title}</h3>
                    <p className="text-xs text-slate-600 leading-relaxed font-medium">Active Zone</p>
                  </div>
                </Popup>
              </Polygon>
            )
          ))}

          {evacuationCenters.map((evac) => (
            <Marker key={evac.id} position={evac.position} icon={EvacIcon}>
              <Popup>
                <div className="p-1">
                  <h3 className="text-sm font-bold text-emerald-700 mb-1">{evac.name}</h3>
                  <p className="text-xs text-slate-600 leading-relaxed font-medium">Type: {evac.type}</p>
                  <div className="mt-2 text-[10px] text-emerald-600 font-bold uppercase tracking-wider">Safe Zone</div>
                </div>
              </Popup>
            </Marker>
          ))}

          {governmentFacilities.map((gov) => (
            <Marker key={gov.id} position={gov.position} icon={GovIcon}>
              <Popup>
                <div className="p-1">
                  <h3 className="text-sm font-bold text-orange-700 mb-1">{gov.name}</h3>
                  <p className="text-xs text-slate-600 leading-relaxed font-medium">Category: {gov.type}</p>
                  <div className="mt-2 text-[10px] text-orange-600 font-bold uppercase tracking-wider">Institutional Support</div>
                </div>
              </Popup>
            </Marker>
          ))}


          {landmarks.map((landmark) => (
            <Marker key={landmark.id} position={landmark.position} icon={DefaultIcon}>
              <Popup><strong>{landmark.title}</strong><br/>{landmark.desc}</Popup>
            </Marker>
          ))}

          {userLocation ? (
            <Marker position={userLocation} icon={UserIcon}><Popup>Your Location</Popup></Marker>
          ) : (
            <Marker position={[14.5995, 120.9842]} icon={DefaultIcon}><Popup>Manila HQ</Popup></Marker>
          )}
        </MapContainer>

        <HUD userCount={12} alertCount={3} />
        <Legend />

        <button
          onClick={handleGetLocation}
          disabled={isLocating}
          className="absolute bottom-6 left-6 z-10 flex items-center gap-2 px-4 py-2 bg-white/90 backdrop-blur-md rounded-full shadow-lg border border-slate-200 text-slate-700 text-sm font-semibold hover:bg-cyan-500 hover:text-white transition-all disabled:opacity-50"
        >
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className={`w-4 h-4 ${isLocating ? 'animate-spin' : ''}`}><path d="M12 22s-8-4.5-8-11.8A8 8 0 0 1 12 2a8 8 0 0 1 8 8.2c0 7.3-8 11.8-8 11.8z"/><circle cx="12" cy="10" r="3"/></svg>
          {isLocating ? "Locating..." : "Find Me"}
        </button>
      </div>
    </div>
  );
}
