import Chart from 'chart.js/auto';

// 1. CHRONOLOGICAL DIVISION MARKERS
const lapMarkersPlugin = {
  id: 'lapMarkers',
  afterDraw: (chart) => {
    const lapConfig = chart.config.options.plugins.lapMarkers || {};
    const lapMarkers = lapConfig.markers || [];
    const isolatedLabel = lapConfig.isolatedLabel;
    
    const { ctx, chartArea, scales } = chart;
    const { top, bottom } = chartArea;

    ctx.save();
    lapMarkers.forEach((markerTime, index) => {
      const x = scales.x.getPixelForValue(markerTime);

      if (x >= chartArea.left && x <= chartArea.right) {
        // Only draw the vertical dashed line if we are NOT isolating a lap
        if (!isolatedLabel && index > 0) {
          ctx.beginPath();
          ctx.moveTo(x, top);
          ctx.lineTo(x, bottom);
          ctx.lineWidth = 1;
          ctx.strokeStyle = '#cbd5e1'; 
          ctx.setLineDash([4, 4]);     
          ctx.stroke();
        }

        ctx.fillStyle = '#475569'; 
        ctx.font = 'bold 10px sans-serif';
        ctx.textAlign = 'left'; 
        
        const labelText = isolatedLabel ? isolatedLabel : `Lap ${index + 1}`;
        ctx.fillText(labelText, x + 6, top + 15);
      }
    });
    ctx.restore();
  }
};

// 2. LIVE MOUSE INTERACTION CROSSHAIRS
const verticalCrosshairPlugin = {
  id: 'verticalCrosshair',
  afterDraw: (chart) => {
    if (chart.tooltip?._active?.length) {
      const activePoint = chart.tooltip._active[0];
      const ctx = chart.ctx;
      const x = activePoint.element.x;
      const topY = chart.chartArea.top;
      const bottomY = chart.chartArea.bottom;

      ctx.save();
      ctx.beginPath();
      ctx.moveTo(x, topY);
      ctx.lineTo(x, bottomY);
      ctx.lineWidth = 1.5;
      ctx.strokeStyle = '#ef4444'; 
      ctx.setLineDash([]); 
      ctx.stroke();
      ctx.restore();
    }
  }
};

// 3. THE LIVEVIEW HOOK
export const HeartRateChart = {
  mounted() {
    this.renderChart();
  },

  // 💻 THE BULLETPROOF FIX: Nuke the cached instance and redraw from scratch on every change
  updated() {
    if (this.chart) {
      this.chart.destroy();
    }
    this.renderChart();
  },

  destroyed() {
    if (this.chart) {
      this.chart.destroy();
    }
  },

  // Isolated chart initialization method
  renderChart() {
    const rawData = JSON.parse(this.el.dataset.points || "[]");
    const lapConfig = JSON.parse(this.el.dataset.laps || '{"markers":[],"isolated_label":null}');
    
    this.labels = rawData.map(p => p.elapsed_minutes);
    this.heartRates = rawData.map(p => p.heart_rate);
    this.distances = rawData.map(p => p.distance_km);

    // Calculate maximum time constraint to explicitly snap the right bounding wall
    const maxTime = this.labels.length > 0 ? Math.max(...this.labels) : 0;

    this.chart = new Chart(this.el, {
      type: 'line',
      data: {
        labels: this.labels,
        datasets: [{
          label: 'Heart Rate',
          data: this.heartRates,
          borderColor: '#ef4444',
          borderWidth: 2,
          pointRadius: 0, 
          fill: true,
          backgroundColor: 'rgba(239, 68, 68, 0.08)',
          tension: 0.15
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        interaction: {
          mode: 'index',
          intersect: false
        },
        plugins: {
          legend: { display: false },
          tooltip: {
            displayColors: false,
            padding: { top: 12, bottom: 12, left: 16, right: 16 },
            titleMarginBottom: 8,
            bodySpacing: 6,
            callbacks: {
              label: (context) => {
                const dataIndex = context.dataIndex;
                const currentHr = context.parsed.y;
                const currentDistance = this.distances[dataIndex] || 0;

                return [
                  `❤️ Heart Rate: ${currentHr} BPM`,
                  `🏃 Distance: ${currentDistance.toFixed(2)} km`
                ];
              },
              title: (context) => {
                const timeInMinutes = context[0].parsed.x;
                return `Time: ${timeInMinutes.toFixed(2)} min`;
              }
            }
          },
          lapMarkers: {
            markers: lapConfig.markers,
            isolatedLabel: lapConfig.isolated_label
          }
        },
        scales: {
          x: {
            type: 'linear',
            min: 0,
            max: maxTime, // ◄ Forces the graph line to stretch completely to the right edge
            title: { display: true, text: 'Elapsed Workout Time (Minutes)' },
            grid: { display: false }
          },
          y: {
            title: { display: true, text: 'Beats Per Minute' },
            suggestedMin: 60,
            suggestedMax: 190
          }
        }
      },
      plugins: [lapMarkersPlugin, verticalCrosshairPlugin]
    });
  }
};
