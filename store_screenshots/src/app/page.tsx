"use client";

import { toPng } from "html-to-image";
import { useSearchParams } from "next/navigation";
import { Suspense, useEffect, useRef, useState } from "react";
import type { CSSProperties } from "react";

const W = 1320;
const H = 2868;
const PREVIEW_WIDTH = 286;

const EXPORT_SIZES = [
  { id: "iphone-6.9", label: '6.9"', w: 1320, h: 2868 },
  { id: "iphone-6.5", label: '6.5"', w: 1284, h: 2778 },
  { id: "iphone-6.3", label: '6.3"', w: 1206, h: 2622 },
  { id: "iphone-6.1", label: '6.1"', w: 1125, h: 2436 },
] as const;

const MK_W = 1022;
const MK_H = 2082;
const SC_L = (52 / MK_W) * 100;
const SC_T = (46 / MK_H) * 100;
const SC_W = (918 / MK_W) * 100;
const SC_H = (1990 / MK_H) * 100;
const SC_RX = (126 / 918) * 100;
const SC_RY = (126 / 1990) * 100;

type Slide = {
  id: string;
  kicker: string;
  headline: [string, string];
  detail: string;
  badge: string;
  screen: string;
  palette: {
    background: string;
    foreground: string;
    muted: string;
    accent: string;
    accentSoft: string;
    line: string;
  };
  copyStyle: CSSProperties;
  phoneStyle: CSSProperties;
  cardStyle?: CSSProperties;
  iconStyle?: CSSProperties;
  footer?: string;
};

const SLIDES: Slide[] = [
  {
    id: "01-orders-in-one-place",
    kicker: "收光单",
    headline: ["把订单", "收在一起"],
    detail: "客户、报价、收款和交付都在一处，打开就能继续跟进。",
    badge: "本地优先",
    screen: "/screenshots/dashboard.png",
    palette: {
      background:
        "radial-gradient(circle at 18% 18%, rgba(242,154,57,0.18), transparent 28%), radial-gradient(circle at 84% 12%, rgba(255,231,198,0.95), transparent 18%), linear-gradient(180deg, #fffaf3 0%, #f7efe2 100%)",
      foreground: "#18120d",
      muted: "#655a50",
      accent: "#d97a1c",
      accentSoft: "#ffe7c6",
      line: "rgba(217,122,28,0.14)",
    },
    copyStyle: { left: 92, top: 128, width: 560, textAlign: "left" },
    phoneStyle: { right: 82, bottom: 116, width: 720, transform: "rotate(-6deg)" },
    cardStyle: { left: 82, bottom: 156, width: 310, height: 178 },
    iconStyle: { right: 106, top: 112 },
    footer: "摄影工作室本地接单台账",
  },
  {
    id: "02-no-schedule-collisions",
    kicker: "档期管理",
    headline: ["每天档期", "一眼看清"],
    detail: "按拍摄日期排开日程，周末档和黄金时段不再靠聊天记录回忆。",
    badge: "拍摄排期",
    screen: "/screenshots/calendar.png",
    palette: {
      background:
        "radial-gradient(circle at 68% 18%, rgba(255,214,167,0.18), transparent 22%), linear-gradient(180deg, #231811 0%, #3a271c 44%, #5b3b23 100%)",
      foreground: "#fff8ef",
      muted: "rgba(255,248,239,0.78)",
      accent: "#ffcb7a",
      accentSoft: "rgba(255,231,198,0.18)",
      line: "rgba(255,255,255,0.11)",
    },
    copyStyle: { left: 98, top: 154, width: 462, textAlign: "left" },
    phoneStyle: { right: 84, bottom: 112, width: 690, transform: "rotate(7deg)" },
    cardStyle: { left: 98, bottom: 218, width: 360, height: 168 },
    footer: "看清每天拍什么、几点拍、在哪拍",
  },
  {
    id: "03-clients-in-one-thread",
    kicker: "客户记录",
    headline: ["客户备注", "不再散落"],
    detail: "来源、偏好、最近联系和历史订单集中保存，回访速度更稳。",
    badge: "集中管理",
    screen: "/screenshots/clients.png",
    palette: {
      background:
        "radial-gradient(circle at 14% 14%, rgba(176,122,73,0.15), transparent 24%), linear-gradient(180deg, #f8f0e6 0%, #fcfbf8 100%)",
      foreground: "#18120d",
      muted: "#655a50",
      accent: "#b07a49",
      accentSoft: "#f8ead8",
      line: "rgba(176,122,73,0.16)",
    },
    copyStyle: { right: 94, top: 138, width: 462, textAlign: "left" },
    phoneStyle: { left: 82, bottom: 120, width: 706, transform: "rotate(-8deg)" },
    cardStyle: { right: 94, bottom: 196, width: 330, height: 186 },
    iconStyle: { left: 104, top: 108 },
    footer: "回访前先看完整上下文",
  },
  {
    id: "04-prices-and-progress",
    kicker: "订单台账",
    headline: ["报价进度", "随手可查"],
    detail: "每笔订单的总价、已收、待收和交付状态都摆在同一页里。",
    badge: "报价清晰",
    screen: "/screenshots/orders.png",
    palette: {
      background:
        "radial-gradient(circle at 80% 16%, rgba(93,142,244,0.13), transparent 18%), linear-gradient(180deg, #f4efe7 0%, #eef3f8 100%)",
      foreground: "#18120d",
      muted: "#5d564d",
      accent: "#5d8ef4",
      accentSoft: "#e8f0ff",
      line: "rgba(93,142,244,0.16)",
    },
    copyStyle: { left: 94, top: 154, width: 472, textAlign: "left" },
    phoneStyle: { right: 76, bottom: 110, width: 720, transform: "rotate(5deg)" },
    cardStyle: { left: 94, bottom: 210, width: 336, height: 174 },
    footer: "报价、收款、交付状态同步在眼前",
  },
  {
    id: "05-balance-reminders",
    kicker: "收款跟踪",
    headline: ["尾款到期", "提前记住"],
    detail: "关键账期看得见，登记收款更快，数据默认保存在本机。",
    badge: "无需注册",
    screen: "/screenshots/order-detail.png",
    palette: {
      background:
        "radial-gradient(circle at 18% 22%, rgba(255,203,122,0.18), transparent 24%), linear-gradient(180deg, #201811 0%, #37291f 56%, #4a3425 100%)",
      foreground: "#fff8ef",
      muted: "rgba(255,248,239,0.78)",
      accent: "#ffcb7a",
      accentSoft: "rgba(255,231,198,0.18)",
      line: "rgba(255,255,255,0.12)",
    },
    copyStyle: { left: 96, top: 152, width: 490, textAlign: "left" },
    phoneStyle: { right: 74, bottom: 116, width: 706, transform: "rotate(-4deg)" },
    cardStyle: { left: 94, bottom: 176, width: 350, height: 182 },
    iconStyle: { right: 108, top: 118 },
    footer: "尾款、交付、提醒都留在自己手里",
  },
];

const ASSET_PATHS = [
  "/mockup.png",
  "/app-icon.png",
  ...SLIDES.map((slide) => slide.screen),
];

function preloadImages(paths: string[]) {
  return Promise.all(
    paths.map(
      (path) =>
        new Promise<void>((resolve, reject) => {
          const image = new Image();
          image.onload = () => resolve();
          image.onerror = () => reject(new Error(`Failed to load ${path}`));
          image.src = path;
        }),
    ),
  );
}

function PhoneFrame({
  src,
  style,
}: {
  src: string;
  style?: CSSProperties;
}) {
  return (
    <div
      style={{
        position: "absolute",
        aspectRatio: `${MK_W} / ${MK_H}`,
        filter: "drop-shadow(0 40px 90px rgba(0, 0, 0, 0.24))",
        ...style,
      }}
    >
      <img
        src="/mockup.png"
        alt=""
        draggable={false}
        style={{ display: "block", width: "100%", height: "100%" }}
      />
      <div
        style={{
          position: "absolute",
          zIndex: 10,
          overflow: "hidden",
          left: `${SC_L}%`,
          top: `${SC_T}%`,
          width: `${SC_W}%`,
          height: `${SC_H}%`,
          borderRadius: `${SC_RX}% / ${SC_RY}%`,
        }}
      >
        <img
          src={src}
          alt=""
          draggable={false}
          style={{
            display: "block",
            width: "100%",
            height: "100%",
            objectFit: "cover",
            objectPosition: "top",
          }}
        />
      </div>
    </div>
  );
}

function NoteCard({
  slide,
}: {
  slide: Slide;
}) {
  if (!slide.cardStyle) {
    return null;
  }

  return (
    <div
      style={{
        position: "absolute",
        padding: "28px 28px 22px",
        borderRadius: 34,
        background:
          slide.palette.foreground === "#18120d"
            ? "rgba(255, 255, 255, 0.72)"
            : "rgba(255, 248, 239, 0.1)",
        color: slide.palette.foreground,
        backdropFilter: "blur(24px)",
        border: `1px solid ${slide.palette.line}`,
        boxShadow:
          slide.palette.foreground === "#18120d"
            ? "0 24px 60px rgba(24, 18, 13, 0.08)"
            : "0 24px 60px rgba(0, 0, 0, 0.18)",
        ...slide.cardStyle,
      }}
    >
      <div
        style={{
          fontSize: 20,
          letterSpacing: "0.18em",
          textTransform: "uppercase",
          opacity: 0.78,
          marginBottom: 14,
        }}
      >
        ShotLedger
      </div>
      <div
        style={{
          fontSize: 32,
          lineHeight: 1.24,
          fontFamily: "var(--font-display)",
          marginBottom: 12,
        }}
      >
        {slide.badge}
      </div>
      <div style={{ fontSize: 24, lineHeight: 1.45, color: slide.palette.muted }}>
        {slide.footer ?? slide.detail}
      </div>
    </div>
  );
}

function StoreSlide({
  slide,
  index,
  registerRef,
}: {
  slide: Slide;
  index: number;
  registerRef?: (node: HTMLDivElement | null) => void;
}) {
  return (
    <div
      ref={registerRef}
      style={{
        width: W,
        height: H,
        position: "relative",
        overflow: "hidden",
        background: slide.palette.background,
        color: slide.palette.foreground,
      }}
    >
      <div
        style={{
          position: "absolute",
          inset: 34,
          borderRadius: 42,
          border: `1px solid ${slide.palette.line}`,
        }}
      />
      <div
        style={{
          position: "absolute",
          inset: 0,
          background:
            "radial-gradient(circle at center, rgba(255,255,255,0.14), transparent 58%)",
          opacity: slide.palette.foreground === "#18120d" ? 0.5 : 0.24,
        }}
      />
      <div
        style={{
          position: "absolute",
          left: 78,
          top: 70,
          display: "inline-flex",
          alignItems: "center",
          gap: 14,
          padding: "14px 20px",
          borderRadius: 999,
          background:
            slide.palette.foreground === "#18120d"
              ? "rgba(255, 252, 248, 0.82)"
              : "rgba(255, 248, 239, 0.1)",
          backdropFilter: "blur(18px)",
          border: `1px solid ${slide.palette.line}`,
          fontSize: 24,
          letterSpacing: "0.14em",
          textTransform: "uppercase",
          color: slide.palette.muted,
        }}
      >
        <span>{String(index + 1).padStart(2, "0")}</span>
        <span>Apple App Store</span>
      </div>
      <div
        style={{
          position: "absolute",
          display: "flex",
          alignItems: "center",
          gap: 18,
          padding: "16px 22px",
          borderRadius: 28,
          background:
            slide.palette.foreground === "#18120d"
              ? "rgba(255, 252, 248, 0.84)"
              : "rgba(255, 248, 239, 0.12)",
          border: `1px solid ${slide.palette.line}`,
          boxShadow:
            slide.palette.foreground === "#18120d"
              ? "0 16px 40px rgba(24, 18, 13, 0.08)"
              : "0 16px 40px rgba(0, 0, 0, 0.16)",
          ...(slide.iconStyle ?? { right: 100, top: 108 }),
        }}
      >
        <img
          src="/app-icon.png"
          alt=""
          draggable={false}
          style={{ width: 74, height: 74, borderRadius: 22 }}
        />
        <div style={{ display: "grid", gap: 4 }}>
          <div style={{ fontSize: 30, fontWeight: 700 }}>收光单</div>
          <div style={{ fontSize: 22, color: slide.palette.muted }}>{slide.badge}</div>
        </div>
      </div>
      <div style={{ position: "absolute", ...slide.copyStyle }}>
        <div
          style={{
            marginBottom: 24,
            fontSize: 28,
            letterSpacing: "0.22em",
            textTransform: "uppercase",
            color: slide.palette.muted,
          }}
        >
          {slide.kicker}
        </div>
        <h1
          style={{
            margin: 0,
            fontFamily: "var(--font-display)",
            fontSize: 110,
            lineHeight: 0.95,
            letterSpacing: "-0.05em",
          }}
        >
          <span style={{ display: "block" }}>{slide.headline[0]}</span>
          <span style={{ display: "block" }}>{slide.headline[1]}</span>
        </h1>
        <p
          style={{
            marginTop: 28,
            fontSize: 34,
            lineHeight: 1.48,
            color: slide.palette.muted,
          }}
        >
          {slide.detail}
        </p>
      </div>
      <NoteCard slide={slide} />
      <div
        style={{
          position: "absolute",
          left: 0,
          right: 0,
          bottom: 54,
          display: "flex",
          justifyContent: "center",
        }}
      >
        <div
          style={{
            display: "inline-flex",
            alignItems: "center",
            gap: 16,
            padding: "16px 24px",
            borderRadius: 999,
            background:
              slide.palette.foreground === "#18120d"
                ? "rgba(255, 252, 248, 0.78)"
                : "rgba(255, 248, 239, 0.12)",
            border: `1px solid ${slide.palette.line}`,
            color: slide.palette.muted,
            fontSize: 24,
          }}
        >
          <span
            style={{
              width: 12,
              height: 12,
              borderRadius: 999,
              background: slide.palette.accent,
              boxShadow: `0 0 0 8px ${slide.palette.accentSoft}`,
            }}
          />
          <span>{slide.footer ?? "摄影工作室本地接单台账"}</span>
        </div>
      </div>
      <PhoneFrame src={slide.screen} style={slide.phoneStyle} />
    </div>
  );
}

function ScreenshotsPage() {
  const searchParams = useSearchParams();
  const exportMode = searchParams.get("export") === "1";
  const exportNodes = useRef<Record<string, HTMLDivElement | null>>({});
  const hasStarted = useRef(false);
  const [ready, setReady] = useState(false);
  const [status, setStatus] = useState("正在加载素材");
  const [logs, setLogs] = useState<string[]>([]);

  useEffect(() => {
    let active = true;

    const load = async () => {
      try {
        await preloadImages(ASSET_PATHS);
        await document.fonts.ready;
        if (!active) {
          return;
        }
        setReady(true);
        setStatus(exportMode ? "准备导出" : "预览已就绪");
      } catch (error) {
        if (!active) {
          return;
        }
        setStatus(error instanceof Error ? error.message : "素材加载失败");
      }
    };

    void load();

    return () => {
      active = false;
    };
  }, [exportMode]);

  useEffect(() => {
    if (!ready || !exportMode || hasStarted.current) {
      return;
    }

    hasStarted.current = true;
    void exportAll();
  }, [ready, exportMode]);

  async function exportAll() {
    setLogs([]);
    setStatus("开始导出");

    try {
      for (const size of EXPORT_SIZES) {
        setStatus(`导出 ${size.label} 规格`);
        for (const [index, slide] of SLIDES.entries()) {
          const node = exportNodes.current[slide.id];
          if (!node) {
            throw new Error(`Missing slide node: ${slide.id}`);
          }

          const dataUrl = await toPng(node, {
            cacheBust: true,
            pixelRatio: 1,
            canvasWidth: size.w,
            canvasHeight: size.h,
            width: W,
            height: H,
          });

          const filename = `${size.id}/${String(index + 1).padStart(2, "0")}-${slide.id}.png`;
          const response = await fetch("/api/save", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ filename, dataUrl }),
          });

          if (!response.ok) {
            throw new Error(`Failed to save ${filename}`);
          }

          setLogs((current) => [...current, `已保存 ${filename}`]);
          await new Promise((resolve) => window.setTimeout(resolve, 60));
        }
      }

      setStatus("导出完成");
      document.title = "Export complete";
      (window as Window & { __EXPORT_DONE__?: boolean }).__EXPORT_DONE__ = true;
    } catch (error) {
      const message = error instanceof Error ? error.message : "导出失败";
      setStatus(message);
      document.title = `Export failed: ${message}`;
      throw error;
    }
  }

  return (
    <div
      style={{
        minHeight: "100vh",
        background:
          "radial-gradient(circle at top, rgba(242,154,57,0.12), transparent 28%), linear-gradient(180deg, #fffaf4 0%, #f2eadf 100%)",
        color: "#18120d",
        position: "relative",
        overflowX: "hidden",
      }}
    >
      <main
        style={{
          width: "min(1440px, calc(100vw - 40px))",
          margin: "0 auto",
          padding: "36px 0 56px",
        }}
      >
        <section
          style={{
            padding: "28px 28px 24px",
            borderRadius: 34,
            background: "rgba(255, 252, 248, 0.76)",
            backdropFilter: "blur(20px)",
            border: "1px solid rgba(176, 122, 73, 0.14)",
            boxShadow: "0 20px 60px rgba(24, 18, 13, 0.08)",
          }}
        >
          <div
            style={{
              display: "flex",
              flexWrap: "wrap",
              gap: 16,
              alignItems: "center",
              justifyContent: "space-between",
            }}
          >
            <div style={{ maxWidth: 720 }}>
              <div
                style={{
                  fontSize: 14,
                  letterSpacing: "0.2em",
                  textTransform: "uppercase",
                  color: "#8b6c4f",
                  marginBottom: 10,
                }}
              >
                ShotLedger App Store Assets
              </div>
              <h1
                style={{
                  margin: 0,
                  fontFamily: "var(--font-display)",
                  fontSize: 54,
                  lineHeight: 0.98,
                  letterSpacing: "-0.04em",
                }}
              >
                苹果上架截图生成页
              </h1>
              <p style={{ margin: "14px 0 0", fontSize: 18, lineHeight: 1.6, color: "#655a50" }}>
                5 张原始 iPhone 图来自 iOS 模拟器，当前页面会输出 4 组苹果尺寸 PNG 到
                <code style={{ marginLeft: 6 }}>output/app-store</code>。
              </p>
            </div>
            <div style={{ display: "flex", gap: 12, alignItems: "center", flexWrap: "wrap" }}>
              <button
                type="button"
                onClick={() => void exportAll()}
                disabled={!ready}
                style={{
                  border: "none",
                  borderRadius: 999,
                  padding: "14px 22px",
                  background: ready ? "#d97a1c" : "#d7c7b8",
                  color: "#fffaf4",
                  fontSize: 16,
                  fontWeight: 700,
                  cursor: ready ? "pointer" : "not-allowed",
                }}
              >
                导出全部尺寸
              </button>
              <div
                style={{
                  padding: "12px 16px",
                  borderRadius: 999,
                  background: "#fff7ee",
                  border: "1px solid rgba(217,122,28,0.16)",
                  color: "#8b6c4f",
                  fontSize: 15,
                }}
              >
                {status}
              </div>
            </div>
          </div>
          <div
            style={{
              display: "flex",
              flexWrap: "wrap",
              gap: 10,
              marginTop: 22,
            }}
          >
            {EXPORT_SIZES.map((size) => (
              <span
                key={size.id}
                style={{
                  padding: "10px 14px",
                  borderRadius: 999,
                  background: "#f8ead8",
                  color: "#8b6c4f",
                  fontSize: 14,
                }}
              >
                {size.label} · {size.w}×{size.h}
              </span>
            ))}
          </div>
        </section>

        <section
          style={{
            display: "grid",
            gridTemplateColumns: "repeat(auto-fit, minmax(286px, 1fr))",
            gap: 22,
            marginTop: 28,
          }}
        >
          {SLIDES.map((slide, index) => {
            const scale = PREVIEW_WIDTH / W;
            return (
              <div
                key={slide.id}
                style={{
                  padding: 12,
                  borderRadius: 26,
                  background: "rgba(255, 255, 255, 0.72)",
                  border: "1px solid rgba(176, 122, 73, 0.12)",
                  boxShadow: "0 18px 40px rgba(24, 18, 13, 0.08)",
                }}
              >
                <div
                  style={{
                    width: PREVIEW_WIDTH,
                    height: H * scale,
                    overflow: "hidden",
                    borderRadius: 18,
                    margin: "0 auto",
                    background: "#fff",
                  }}
                >
                  <div style={{ transform: `scale(${scale})`, transformOrigin: "top left" }}>
                    <StoreSlide slide={slide} index={index} />
                  </div>
                </div>
              </div>
            );
          })}
        </section>

        <section
          style={{
            marginTop: 28,
            padding: "20px 24px",
            borderRadius: 26,
            background: "rgba(255, 252, 248, 0.72)",
            border: "1px solid rgba(176, 122, 73, 0.14)",
          }}
        >
          <div style={{ fontSize: 15, color: "#8b6c4f", marginBottom: 10 }}>导出日志</div>
          <div
            style={{
              display: "grid",
              gap: 6,
              minHeight: 28,
              fontSize: 14,
              color: "#655a50",
            }}
          >
            {logs.length === 0 ? <span>等待导出...</span> : logs.map((log) => <span key={log}>{log}</span>)}
          </div>
        </section>
      </main>

      <div
        aria-hidden="true"
        style={{
          position: "absolute",
          left: -99999,
          top: 0,
          width: W,
          height: H * SLIDES.length,
          pointerEvents: "none",
        }}
      >
        {SLIDES.map((slide, index) => (
          <div key={slide.id} style={{ width: W, height: H }}>
            <StoreSlide
              slide={slide}
              index={index}
              registerRef={(node) => {
                exportNodes.current[slide.id] = node;
              }}
            />
          </div>
        ))}
      </div>
    </div>
  );
}

export default function Home() {
  return (
    <Suspense fallback={<div style={{ padding: 24 }}>Loading...</div>}>
      <ScreenshotsPage />
    </Suspense>
  );
}
