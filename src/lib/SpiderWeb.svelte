<script lang="ts">
  import { onMount } from 'svelte';

  let canvas: HTMLCanvasElement;
  let stage: HTMLDivElement;

  onMount(() => {
    const context = canvas.getContext('2d', { alpha: true });
    if (!context) {
      stage.dataset.webgl = 'unavailable';
      return;
    }

    const reducedQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
    let reducedMotion = reducedQuery.matches;
    let width = 1;
    let height = 1;
    let dpr = 1;
    let frame = 0;
    let visible = true;
    let lastFrame = 0;
    let lastBurstAt = 0;
    let burstUntil = 0;
    let nextBurstAt = 9000 + Math.random() * 6000;
    let pointerX = 0;
    let pointerY = 0;
    let targetX = 0;
    let targetY = 0;
    let disposed = false;
    let resizeObserver: ResizeObserver | undefined;
    let intersectionObserver: IntersectionObserver | undefined;
    let seed = 0;
    const nodes: { x: number; y: number; depth: number }[] = [];
    const rings = [0.18, 0.31, 0.46, 0.63, 0.82, 1];
    const spokes = 24;

    const makeWeb = () => {
      nodes.length = 0;
      for (let ring = 0; ring < rings.length; ring++) {
        for (let spoke = 0; spoke < spokes; spoke++) {
          const angle = (Math.PI * 2 * spoke) / spokes + (ring % 2 ? 0.045 : 0);
          const uneven = 0.88 + 0.12 * Math.sin(spoke * 2.31 + ring * 1.4);
          const radius = rings[ring] * uneven;
          nodes.push({
            x: Math.cos(angle) * radius,
            y: Math.sin(angle) * radius,
            depth: ring / (rings.length - 1)
          });
        }
      }
    };

    const resize = () => {
      const rect = stage.getBoundingClientRect();
      width = Math.max(1, rect.width);
      height = Math.max(1, rect.height);
      dpr = Math.min(window.devicePixelRatio || 1, 1.5);
      canvas.width = Math.round(width * dpr);
      canvas.height = Math.round(height * dpr);
      context!.setTransform(dpr, 0, 0, dpr, 0, 0);
      draw(lastFrame, true);
    };

    const onPointerMove = (event: PointerEvent) => {
      if (reducedMotion || event.pointerType === 'touch') return;
      const rect = stage.getBoundingClientRect();
      targetX = ((event.clientX - rect.left) / Math.max(rect.width, 1) - 0.5) * 0.65;
      targetY = ((event.clientY - rect.top) / Math.max(rect.height, 1) - 0.5) * 0.55;
    };
    const onPointerLeave = () => { targetX = 0; targetY = 0; };

    const draw = (time: number, staticFrame = false) => {
      if (!context || disposed) return;
      context.clearRect(0, 0, width, height);
      const cx = width * 0.5;
      const cy = height * 0.49;
      const radius = Math.min(width * 0.39, height * 0.44, 255);
      const elapsed = staticFrame || reducedMotion ? 0 : time * 0.00018;
      const isBurst = !reducedMotion && time < burstUntil;
      const jitter = isBurst ? (Math.sin(time * 0.13) * 2.4 + (Math.random() - 0.5) * 1.6) : 0;
      const px = reducedMotion ? 0 : pointerX;
      const py = reducedMotion ? 0 : pointerY;

      // Faint peripheral threads establish depth without filling the entire scene.
      context.save();
      context.translate(cx + jitter, cy);
      context.rotate(elapsed * 0.16 + px * 0.18);
      for (let i = 0; i < 4; i++) {
        context.beginPath();
        context.ellipse(0, 0, radius * (1.08 + i * 0.11), radius * (0.68 + i * 0.07), (i % 2 ? -1 : 1) * 0.24, 0, Math.PI * 2);
        context.strokeStyle = `rgba(255,54,94,${0.055 - i * 0.009})`;
        context.lineWidth = 0.7;
        context.stroke();
      }
      context.restore();

      const projected = nodes.map((node, index) => {
        const angle = Math.atan2(node.y, node.x) + elapsed * (0.13 + node.depth * 0.07);
        const wobble = Math.sin(time * 0.0007 + index * 0.41) * (reducedMotion ? 0 : 0.009);
        const localRadius = radius * (Math.hypot(node.x, node.y) + wobble);
        const webX = Math.cos(angle) * localRadius;
        const webY = Math.sin(angle) * localRadius * 0.88;
        const dx = (webX / Math.max(radius, 1)) - px;
        const dy = (webY / Math.max(radius, 1)) - py;
        const influence = reducedMotion ? 0 : Math.max(0, 1 - Math.hypot(dx, dy) / 0.95);
        return {
          x: cx + webX + px * 20 + Math.cos(angle * 2.3) * influence * 15 + jitter,
          y: cy + webY + py * 15 + Math.sin(angle * 2.1) * influence * 12,
          depth: node.depth,
          angle
        };
      });

      const line = (a: number, b: number, alpha: number, widthPx = 0.8) => {
        const start = projected[a], end = projected[b];
        if (!start || !end) return;
        context!.beginPath();
        context!.moveTo(start.x, start.y);
        context!.lineTo(end.x, end.y);
        context!.strokeStyle = `rgba(255,54,94,${alpha})`;
        context!.lineWidth = widthPx;
        context!.stroke();
      };

      // Radial silk lines.
      for (let ring = 0; ring < rings.length; ring++) {
        for (let spoke = 0; spoke < spokes; spoke++) {
          const idx = ring * spokes + spoke;
          if (ring > 0) line(idx - spokes, idx, 0.25 + (1 - ring / rings.length) * 0.22, ring === rings.length - 1 ? 0.8 : 0.65);
          const nextSpoke = ring * spokes + (spoke + 1) % spokes;
          if (ring > 0) line(idx, nextSpoke, 0.19 + (1 - ring / rings.length) * 0.2, 0.65);
          if (ring > 1 && spoke % 2 === 0) line(idx - spokes, ring * spokes + (spoke + 1) % spokes, 0.13, 0.55);
        }
      }

      // Asymmetric web anchors and tension threads.
      const anchorPoints = [
        [cx - radius * 1.18, cy - radius * 0.58], [cx - radius * 1.1, cy + radius * 0.3],
        [cx + radius * 1.14, cy - radius * 0.66], [cx + radius * 1.17, cy + radius * 0.27],
        [cx - radius * 0.56, cy - radius * 1.02], [cx + radius * 0.52, cy - radius * 1.08],
        [cx - radius * 0.55, cy + radius * 0.97], [cx + radius * 0.58, cy + radius * 0.9]
      ];
      for (let i = 0; i < anchorPoints.length; i++) {
        const anchor = anchorPoints[i];
        const target = projected[(i * 17 + 11) % projected.length];
        if (!target) continue;
        context.beginPath();
        context.moveTo(anchor[0], anchor[1]);
        context.quadraticCurveTo((anchor[0] + target.x) * 0.5 + Math.sin(elapsed + i) * 8, (anchor[1] + target.y) * 0.5, target.x, target.y);
        context.strokeStyle = `rgba(255,54,94,${isBurst ? 0.65 : 0.28})`;
        context.lineWidth = isBurst ? 1.2 : 0.7;
        context.stroke();
        context.beginPath();
        context.arc(anchor[0], anchor[1], isBurst ? 2.4 : 1.5, 0, Math.PI * 2);
        context.fillStyle = '#ff365e';
        context.fill();
      }

      // Nodes brighten in response to the pointer and during brief signal bursts.
      for (const node of projected) {
        const distance = Math.hypot(node.x - (cx + px * 30), node.y - (cy + py * 25));
        const glow = Math.max(0, 1 - distance / (radius * 0.95));
        context.beginPath();
        context.arc(node.x, node.y, 0.65 + glow * 1.1 + (isBurst ? 0.5 : 0), 0, Math.PI * 2);
        context.fillStyle = isBurst ? 'rgba(255,145,164,0.95)' : `rgba(255,100,128,${0.25 + glow * 0.62})`;
        context.fill();
      }

      // Tiny, short-lived horizontal displacement bands; separate from the site's existing glitch system.
      if (isBurst) {
        for (let i = 0; i < 4; i++) {
          const y = cy - radius + Math.random() * radius * 2;
          context.fillStyle = i % 2 ? 'rgba(255,54,94,0.11)' : 'rgba(255,255,255,0.045)';
          context.fillRect(cx - radius * 1.18 + jitter * 2, y, radius * 2.36, 1 + Math.random() * 2);
        }
      }
      if (!reducedMotion && !staticFrame && time - lastBurstAt > nextBurstAt) {
        lastBurstAt = time;
        burstUntil = time + 260;
        nextBurstAt = 9000 + Math.random() * 9000;
      }
    };

    const animate = (time = 0) => {
      frame = 0;
      if (disposed || !visible || reducedMotion) return;
      if (lastFrame && time - lastFrame < 32) {
        frame = requestAnimationFrame(animate);
        return;
      }
      const delta = lastFrame ? Math.min((time - lastFrame) / 1000, 0.05) : 0.016;
      lastFrame = time;
      pointerX += (targetX - pointerX) * Math.min(delta * 2.8, 1);
      pointerY += (targetY - pointerY) * Math.min(delta * 2.8, 1);
      draw(time);
      frame = requestAnimationFrame(animate);
    };

    const onVisibility = () => {
      visible = document.visibilityState === 'visible';
      if (visible && !reducedMotion && !frame) frame = requestAnimationFrame(animate);
      if (!visible && frame) { cancelAnimationFrame(frame); frame = 0; }
    };
    const onMotionChange = (event: MediaQueryListEvent) => {
      reducedMotion = event.matches;
      if (reducedMotion) {
        if (frame) cancelAnimationFrame(frame);
        frame = 0;
        pointerX = pointerY = targetX = targetY = 0;
        draw(0, true);
      } else if (visible && !frame) {
        lastFrame = 0;
        frame = requestAnimationFrame(animate);
      }
    };

    makeWeb();
    resizeObserver = new ResizeObserver(resize);
    resizeObserver.observe(stage);
    intersectionObserver = new IntersectionObserver(entries => {
      visible = Boolean(entries[0]?.isIntersecting) && document.visibilityState === 'visible';
      if (visible && !reducedMotion && !frame) frame = requestAnimationFrame(animate);
      if (!visible && frame) { cancelAnimationFrame(frame); frame = 0; }
    }, { threshold: 0.01 });
    intersectionObserver.observe(stage);
    stage.addEventListener('pointermove', onPointerMove, { passive: true });
    stage.addEventListener('pointerleave', onPointerLeave, { passive: true });
    document.addEventListener('visibilitychange', onVisibility);
    reducedQuery.addEventListener?.('change', onMotionChange);
    resize();
    if (!reducedMotion) frame = requestAnimationFrame(animate);

    return () => {
      disposed = true;
      if (frame) cancelAnimationFrame(frame);
      resizeObserver?.disconnect();
      intersectionObserver?.disconnect();
      stage.removeEventListener('pointermove', onPointerMove);
      stage.removeEventListener('pointerleave', onPointerLeave);
      document.removeEventListener('visibilitychange', onVisibility);
      reducedQuery.removeEventListener?.('change', onMotionChange);
    };
  });
</script>

<div class="spiderweb-stage" bind:this={stage}>
  <canvas bind:this={canvas} aria-hidden="true"></canvas>
  <span class="web-status" aria-hidden="true">LIVE / SIGNAL MESH</span>
</div>
