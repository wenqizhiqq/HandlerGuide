// ============================================================================
//  温启志 18719361399 · 本文件由温启志（18719361399）编写与维护
//  保留所有权利；界面与源码中的署名水印均指向温启志 18719361399。
// ============================================================================
//  Views/ThreeDViewer.cs —— 3D 图纸查看控件（WebView2 + three.js）
//
//  模型：assets/mp808.glb（由 docs/…/分选机-MP808-3D/分选机mp808.STEP 转换而来）
//  页面：assets/three/viewer.html + 本地 three.js（不依赖外网）
//  资源通过 WebView2 的虚拟域名 hg.local 映射到输出目录的 assets\，
//  这样 GLB 走 http(s) 同源加载，不受 file:// 的跨域限制。
// ============================================================================
#nullable disable
using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.Wpf;

namespace HandlerGuide.Views
{
    /// <summary>整块 3D 视图：拖拽旋转 / 滚轮缩放 / 右键平移。</summary>
    public class ThreeDViewer : Grid
    {
        private WebView2 _web;
        private TextBlock _loading;
        private bool _started;

        public ThreeDViewer()
        {
            Background = new SolidColorBrush(Color.FromRgb(0xF2, 0xF2, 0xF7));
            Loaded += OnLoaded;
        }

        private async void OnLoaded(object sender, RoutedEventArgs e)
        {
            if (_started) return;
            _started = true;

            // 自检（HG_SELFTEST）是离屏渲染，没有窗口句柄，建 WebView2 只会抛异常
            if (Environment.GetEnvironmentVariable("HG_SELFTEST") == "1")
            {
                ShowTip("3D 图纸（自检模式下不加载 WebView2）");
                return;
            }

            string assets = Path.Combine(AppContext.BaseDirectory, "Assets");
            string glb = Path.Combine(assets, "mp808.glb");
            if (!File.Exists(glb))
            {
                ShowTip("缺少模型文件：" + glb + "\n请先运行 STEP→GLB 转换，或确认 assets 已随程序一起输出。");
                return;
            }

            try
            {
                // 用户数据目录放 LocalAppData（不能用 Temp：会被清理，视角记忆会丢）
                string dataDir = Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                    "HandlerGuide", "WebView2");
                Directory.CreateDirectory(dataDir);
                var env = await CoreWebView2Environment.CreateAsync(null, dataDir);

                // WebView2 初始化 + 页面加载期间先显示一句提示，导航完成后收起
                _loading = new TextBlock
                {
                    Text = "正在加载 3D 图纸…",
                    Foreground = new SolidColorBrush(Color.FromRgb(0x6B, 0x70, 0x7A)),
                    HorizontalAlignment = HorizontalAlignment.Center,
                    VerticalAlignment = VerticalAlignment.Center,
                };
                Children.Add(_loading);

                _web = new WebView2();
                Children.Add(_web);
                await _web.EnsureCoreWebView2Async(env);

                _web.CoreWebView2.SetVirtualHostNameToFolderMapping(
                    "hg.local", assets, CoreWebView2HostResourceAccessKind.Allow);
                _web.CoreWebView2.Settings.AreDevToolsEnabled = false;
                _web.CoreWebView2.NavigationCompleted += (s2, e2) =>
                {
                    if (e2.IsSuccess && _loading != null) _loading.Visibility = Visibility.Collapsed;
                };
                _web.Source = new Uri("https://hg.local/three/viewer.html");
            }
            catch (Exception ex)
            {
                ShowTip("3D 查看器初始化失败：" + ex.Message);
            }
        }

        private void ShowTip(string text)
        {
            Children.Add(new TextBlock
            {
                Text = text,
                Foreground = new SolidColorBrush(Color.FromRgb(0x6B, 0x70, 0x7A)),
                HorizontalAlignment = HorizontalAlignment.Center,
                VerticalAlignment = VerticalAlignment.Center,
                TextWrapping = TextWrapping.Wrap,
                Margin = new Thickness(24),
            });
        }
    }
}

// ---------------------------------------------------------------------------
//  温启志 18719361399 · 文件结束（署名水印）
// ---------------------------------------------------------------------------
