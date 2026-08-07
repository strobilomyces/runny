import L from 'leaflet';
import 'leaflet/dist/leaflet.css';

const ActivityMapHook = {
  mounted() {
    const container = this.el;
    const url = container.dataset.geojsonUrl;
    const loader = container.querySelector('.map-loader');

    // 1. Initialize the Leaflet map container canvas
    const map = L.map(container.id).setView([0, 0], 2);

    // 2. Load free OpenStreetMap map tiles
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      maxZoom: 19,
      attribution: '© OpenStreetMap contributors'
    }).addTo(map);

    // 3. Request your Elixir API PostGIS GeoJSON tracking coordinates
    fetch(url)
      .then(response => response.json())
      .then(geojson => {
        // Isolate the main track path record 
        const pathFeature = geojson.features.find(f => f.properties.type === "route_path");
        const coordinates = pathFeature ? pathFeature.geometry.coordinates : [];

        if (!coordinates || coordinates.length === 0) {
          if (loader) loader.innerText = 'No GPS route path recorded.';
          return;
        }

        // Re-align coordinates for Leaflet layout framework [Lat, Lng]
        const leafletCoords = coordinates.map(coord => [coord[1], coord[0]]);

        // 4. Draw the high-visibility running line route path
        const polyline = L.polyline(leafletCoords, {
          color: '#ff4500',
          weight: 4,
          opacity: 0.85,
          lineJoin: 'round'
        }).addTo(map);

        // 5. Create Start and End HTML element markers
        const startIcon = L.divIcon({
          html: '<div style="background-color: #22c55e; color: white; border: 2px solid white; border-radius: 50%; width: 24px; height: 24px; display: flex; align-items: center; justify-content: center; font-size: 10px; font-weight: bold; shadow: 0 2px 4px rgba(0,0,0,0.3);">S</div>',
          className: 'custom-map-marker',
          iconSize: [24, 24],
          iconAnchor: [12, 12]
        });

        const endIcon = L.divIcon({
          html: '<div style="background-color: #ef4444; color: white; border: 2px solid white; border-radius: 50%; width: 24px; height: 24px; display: flex; align-items: center; justify-content: center; font-size: 10px; font-weight: bold; shadow: 0 2px 4px rgba(0,0,0,0.3);">E</div>',
          className: 'custom-map-marker',
          iconSize: [24, 24],
          iconAnchor: [12, 12]
        });

        // Add markers at the exact start and endpoints of your tracking array
        L.marker(leafletCoords[0], {icon: startIcon}).addTo(map).bindPopup("<b>Start Location</b>");
        L.marker(leafletCoords[leafletCoords.length - 1], {icon: endIcon}).addTo(map).bindPopup("<b>Finish Line</b>");

        // 6. Draw the individual intermediate Lap markers
        geojson.features.forEach(feature => {
          if (feature.properties.type === "lap") {
            const coords = feature.geometry.coordinates;
            const lapNumber = feature.properties.index;

            const lapIcon = L.divIcon({
              html: `<div style="background-color: #3b82f6; color: white; border: 2px solid white; border-radius: 50%; width: 20px; height: 20px; display: flex; align-items: center; justify-content: center; font-size: 9px; font-weight: bold; shadow: 0 1px 3px rgba(0,0,0,0.3);">${lapNumber}</div>`,
              className: 'custom-map-marker',
              iconSize: [24, 24],
              iconAnchor: [10, 10]
            });

            L.marker([coords[1], coords[0]], {icon: lapIcon})
              .addTo(map)
              .bindPopup(`<b>Lap ${lapNumber} Split Point</b>`);
          }
        });

        // 7. Snap view screen straight to boundaries
        map.fitBounds(polyline.getBounds(), { padding: [30, 30] });

        setTimeout(() => {
          map.invalidateSize(true);
        }, 200);

        if (loader) loader.remove();
      })
      .catch(error => {
        console.error('Leaflet marker assembly error:', error);
        if (loader) loader.innerText = 'Error placing track overlays.';
      });
  }
};

export default ActivityMapHook;
