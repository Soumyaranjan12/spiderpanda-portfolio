<script lang="ts">
  import { onMount } from 'svelte';

  /** Called when WebGL is unavailable so the caller can swap in the canvas fallback. */
  export let onunavailable: (() => void) | undefined = undefined;

  let canvas: HTMLCanvasElement;
  let host: HTMLDivElement;

  onMount(() => {
    let disposed = false;
    let frame = 0;
    let renderer: any;
    let resizeObserver: ResizeObserver | undefined;
    let intersectionObserver: IntersectionObserver | undefined;
    let cleanupMedia: (() => void) | undefined;
    let pointerX = 0;
    let pointerY = 0;
    let targetX = 0;
    let targetY = 0;
    let scene: any;
    let camera: any;
    let root: any;
    let motionAllowed = !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    let pageVisible = document.visibilityState === 'visible';
    let inView = true;
    let lastFrame = 0;
    let render: (time?: number) => void = () => {};

    const active = () => pageVisible && inView;

    const stop = () => {
      if (frame) cancelAnimationFrame(frame);
      frame = 0;
    };

    const drawStatic = () => {
      if (!root || !renderer || !scene || !camera) return;
      root.rotation.set(0.08, -0.2, 0);
      renderer.render(scene, camera);
    };

    const start = () => {
      if (!active() || frame) return;
      lastFrame = 0;
      if (!motionAllowed) {
        drawStatic();
        return;
      }
      frame = requestAnimationFrame(render);
    };

    const onPointerMove = (event: PointerEvent) => {
      if (!motionAllowed || !active() || event.pointerType === 'touch') return;
      const rect = host.getBoundingClientRect();
      targetY = ((event.clientX - rect.left) / rect.width - 0.5) * 0.7;
      targetX = ((event.clientY - rect.top) / rect.height - 0.5) * 0.5;
    };
    const onPointerLeave = () => { targetX = 0; targetY = 0; };
    const onVisibility = () => {
      pageVisible = document.visibilityState === 'visible';
      if (active()) start();
      else stop();
    };

    const setup = async () => {
      const THREE = await import('three');
      if (disposed) return;

      scene = new THREE.Scene();
      camera = new THREE.PerspectiveCamera(38, 1, 0.1, 100);
      camera.position.set(0, 0, 7.2);

      renderer = new THREE.WebGLRenderer({
        canvas,
        alpha: true,
        antialias: window.devicePixelRatio < 2,
        powerPreference: 'low-power'
      });
      renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.6));
      renderer.setSize(Math.max(host.clientWidth, 1), Math.max(host.clientHeight, 1), false);
      renderer.setClearColor(0x000000, 0);
      renderer.outputColorSpace = THREE.SRGBColorSpace;

      root = new THREE.Group();
      scene.add(root);

      const sphereGeometry = new THREE.IcosahedronGeometry(1.75, 3);
      const sphereMaterial = new THREE.MeshBasicMaterial({
        color: 0xff365e,
        wireframe: true,
        transparent: true,
        opacity: 0.78
      });
      const sphere = new THREE.Mesh(sphereGeometry, sphereMaterial);
      root.add(sphere);

      const innerGeometry = new THREE.IcosahedronGeometry(1.48, 2);
      const innerMaterial = new THREE.MeshBasicMaterial({
        color: 0xff365e,
        wireframe: true,
        transparent: true,
        opacity: 0.22
      });
      const inner = new THREE.Mesh(innerGeometry, innerMaterial);
      inner.rotation.set(0.24, 0.4, 0.15);
      root.add(inner);

      const points = sphereGeometry.getAttribute('position');
      const nodeGeometry = new THREE.BufferGeometry().setFromPoints(
        Array.from({ length: points.count }, (_, i) =>
          new THREE.Vector3().fromBufferAttribute(points, i)
        )
      );
      const nodes = new THREE.Points(
        nodeGeometry,
        new THREE.PointsMaterial({ color: 0xff7890, size: 0.035, transparent: true, opacity: 0.9, sizeAttenuation: true })
      );
      root.add(nodes);

      const webLines = new THREE.Group();
      const lineMaterial = new THREE.LineBasicMaterial({ color: 0xff365e, transparent: true, opacity: 0.62 });
      const anchors = [
        new THREE.Vector3(-2.45, 0.85, 0.1), new THREE.Vector3(-2.6, -0.35, 0.2),
        new THREE.Vector3(2.45, 0.85, -0.1), new THREE.Vector3(2.6, -0.35, 0.2),
        new THREE.Vector3(-1.6, 2.05, -0.2), new THREE.Vector3(1.6, 2.05, -0.2),
        new THREE.Vector3(-1.6, -2.05, -0.2), new THREE.Vector3(1.6, -2.05, -0.2)
      ];
      for (const anchor of anchors) {
        const direction = anchor.clone().normalize();
        const end = direction.clone().multiplyScalar(1.7);
        const geometry = new THREE.BufferGeometry().setFromPoints([anchor, end]);
        webLines.add(new THREE.Line(geometry, lineMaterial));
      }
      root.add(webLines);

      const starGeometry = new THREE.BufferGeometry();
      const starPositions = new Float32Array(90 * 3);
      for (let i = 0; i < 90; i++) {
        const radius = 2.1 + Math.random() * 1.25;
        const angle = Math.random() * Math.PI * 2;
        const y = (Math.random() - 0.5) * 4.7;
        starPositions[i * 3] = Math.cos(angle) * radius;
        starPositions[i * 3 + 1] = y;
        starPositions[i * 3 + 2] = (Math.random() - 0.5) * 1.8;
      }
      starGeometry.setAttribute('position', new THREE.BufferAttribute(starPositions, 3));
      const stars = new THREE.Points(
        starGeometry,
        new THREE.PointsMaterial({ color: 0xff365e, size: 0.018, transparent: true, opacity: 0.5, sizeAttenuation: true })
      );
      scene.add(stars);

      const resize = () => {
        if (!renderer || !camera) return;
        const width = Math.max(host.clientWidth, 1);
        const height = Math.max(host.clientHeight, 1);
        camera.aspect = width / height;
        camera.position.z = width < 480 ? 8.3 : width < 760 ? 7.7 : 7.2;
        camera.updateProjectionMatrix();
        renderer.setSize(width, height, false);
      };
      resizeObserver = new ResizeObserver(resize);
      resizeObserver.observe(host);
      resize();

      const reducedQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
      const onMotionChange = (event: MediaQueryListEvent) => {
        motionAllowed = !event.matches;
        if (!motionAllowed) {
          stop();
          drawStatic();
        } else {
          start();
        }
      };
      reducedQuery.addEventListener?.('change', onMotionChange);
      cleanupMedia = () => reducedQuery.removeEventListener?.('change', onMotionChange);

      render = (time = 0) => {
        frame = 0;
        if (disposed || !renderer || !scene || !camera || !root) return;
        if (!active()) return;
        if (!motionAllowed) {
          drawStatic();
          return;
        }
        if (lastFrame && time - lastFrame < 30) {
          frame = requestAnimationFrame(render);
          return;
        }
        const delta = lastFrame ? Math.min((time - lastFrame) / 1000, 0.05) : 0.016;
        lastFrame = time;
        pointerX += (targetX - pointerX) * Math.min(delta * 2.4, 1);
        pointerY += (targetY - pointerY) * Math.min(delta * 2.4, 1);
        root.rotation.x = 0.08 + pointerX + Math.sin(time * 0.00022) * 0.07;
        root.rotation.y += delta * 0.13 + (pointerY - root.rotation.y) * 0.008;
        root.rotation.z = Math.sin(time * 0.00018) * 0.035;
        renderer.render(scene, camera);
        frame = requestAnimationFrame(render);
      };

      host.addEventListener('pointermove', onPointerMove, { passive: true });
      host.addEventListener('pointerleave', onPointerLeave, { passive: true });
      document.addEventListener('visibilitychange', onVisibility);
      intersectionObserver = new IntersectionObserver(entries => {
        inView = Boolean(entries[0]?.isIntersecting);
        if (active()) start();
        else stop();
      }, { threshold: 0.01 });
      intersectionObserver.observe(host);

      if (motionAllowed) start();
      else drawStatic();
    };

    void setup().catch(() => {
      host.dataset.webgl = 'unavailable';
      host.classList.add('sphere-fallback');
      onunavailable?.();
    });

    return () => {
      disposed = true;
      stop();
      resizeObserver?.disconnect();
      intersectionObserver?.disconnect();
      cleanupMedia?.();
      host.removeEventListener('pointermove', onPointerMove);
      host.removeEventListener('pointerleave', onPointerLeave);
      document.removeEventListener('visibilitychange', onVisibility);
      if (scene) {
        scene.traverse((object: any) => {
          const mesh = object as any;
          if (mesh.geometry) mesh.geometry.dispose();
          if (Array.isArray(mesh.material)) mesh.material.forEach((material: any) => material.dispose());
          else if (mesh.material) mesh.material.dispose();
        });
      }
      renderer?.dispose();
    };
  });
</script>

<div class="sphere-stage" bind:this={host}>
  <canvas bind:this={canvas} aria-hidden="true"></canvas>
  <div class="sphere-crosshair" aria-hidden="true"></div>
  <div class="sphere-core" aria-hidden="true"></div>
</div>

<style>
  .sphere-stage {
    position: absolute;
    inset: 0;
    overflow: hidden;
    touch-action: pan-y;
    cursor: crosshair;
    isolation: isolate;
  }
  canvas {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    display: block;
    outline: none;
  }
  .sphere-crosshair {
    position: absolute;
    inset: 13%;
    border: 1px solid #ff365e18;
    border-radius: 50%;
    pointer-events: none;
    transform: rotate(-24deg) scaleY(.43);
  }
  .sphere-core {
    position: absolute;
    inset: 20%;
    border: 1px dashed #ff365e18;
    border-radius: 50%;
    pointer-events: none;
    transform: rotate(32deg) scaleY(.7);
  }
  :global(.sphere-fallback)::before {
    content: '';
    position: absolute;
    inset: 14%;
    border: 1px solid #ff365e65;
    border-radius: 50%;
    background: repeating-conic-gradient(from 4deg, transparent 0deg 10deg, #ff365e22 10.2deg 10.7deg);
    box-shadow: inset 0 0 70px #ff365e10, 0 0 55px #ff365e13;
  }
  @media (prefers-reduced-motion: reduce) {
    .sphere-stage { cursor: default; }
  }
</style>
