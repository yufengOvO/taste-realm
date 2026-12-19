import { defineConfig, loadEnv } from "vite";
import vue from "@vitejs/plugin-vue";
import { resolve } from "path";

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), "");
  const apiTarget = (env.VITE_API_TARGET || "").replace(/\/$/, "");
  const apiBaseUrl = (env.VITE_API_BASE_URL || "/api").replace(/\/$/, "");
  const proxyPrefix = apiBaseUrl.startsWith("/") ? apiBaseUrl : "/api";
  const escapedPrefix = proxyPrefix.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

  return {
    plugins: [vue()],
    server: {
      host: "0.0.0.0", // 解决控制台：Network: use --host to expose
      port: Number(env.VITE_DEV_PORT) || 8080,
      hmr: true, // 开启热更新
      open: true, // 启动浏览器打开
      proxy: apiTarget
        ? {
            // 跨域代理（目标地址从 .env 的 VITE_API_TARGET 读取）
            [proxyPrefix]: {
              target: apiTarget,
              changeOrigin: true,
              rewrite: (path) => path.replace(new RegExp(`^${escapedPrefix}`), ""),
            },
          }
        : undefined,
    },
    // vite 别名
    resolve: {
      alias: [
        {
          find: "@",
          replacement: resolve(__dirname, "src"),
        },
      ],
    },
  };
});
