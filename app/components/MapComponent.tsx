"use client";

import { useEffect, useState } from "react";
import { MapContainer, TileLayer, Marker, Popup, ZoomControl } from "react-leaflet";
import "leaflet/dist/leaflet.css";
import L from "leaflet";

// Fix Leaflet marker icons by pointing to unpkg CDN instead of relying on Next.js resolving the CSS URLs
// because Next.js sometimes struggles without a dedicated loader setup
const DefaultIcon = L.icon({
  iconUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png",
  iconRetinaUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png",
  shadowUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png",
  iconSize: [25, 41],
  iconAnchor: [12, 41],
  popupAnchor: [1, -34],
});

export default function MapComponent() {
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
  }, []);

  if (!mounted) {
    return (
      <div className="w-full h-full flex items-center justify-center bg-gray-900 animate-pulse rounded-2xl border border-white/5">
        <div className="text-white/50 text-sm font-medium tracking-wide">Initializing Map Engine...</div>
      </div>
    );
  }

  // Use a beautifully stylized CartoDB Dark Matter tile layer for a premium, sleek feel
  return (
    <div className="w-full h-full relative group rounded-2xl overflow-hidden shadow-2xl border border-white/10 transition-all duration-700 hover:shadow-cyan-500/20">
      <MapContainer
        center={[40.7128, -74.006]} // NY Coordinates
        zoom={13}
        zoomControl={false}
        className="w-full h-full z-0"
      >
        <TileLayer
          url="https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png"
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors &copy; <a href="https://carto.com/attributions">CARTO</a>'
        />
        <ZoomControl position="bottomright" />
        
        <Marker position={[40.7128, -74.006]} icon={DefaultIcon}>
          <Popup className="premium-popup">
            <div className="p-1">
              <h3 className="text-sm font-bold text-gray-900 mb-1">New York Base</h3>
              <p className="text-xs text-gray-600">Dynamic Map Location</p>
            </div>
          </Popup>
        </Marker>
      </MapContainer>
    </div>
  );
}
