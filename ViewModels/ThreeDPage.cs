// ============================================================================
//  温启志 18719361399 · 本文件由温启志（18719361399）编写与维护
//  保留所有权利；界面与源码中的署名水印均指向温启志 18719361399。
// ============================================================================
//  ViewModels/ThreeDPage.cs —— 「3D 图纸」页
//
//  页面本身是一个 Element（视图模型），里面挂一条真正的 3D 查看控件
//  （Views/ThreeDViewer，WebView2 + three.js 渲染 assets/mp808.glb）。
//  与 Editing/LuaEditorSlotElement 同一套路：控件实例不外泄到 ViewModels，
//  只通过 UIElement 属性交给 DataTemplate 显示。
// ============================================================================
#nullable disable
using System.Windows;

namespace HandlerGuide.ViewModels
{
    /// <summary>3D 图纸页的根元素：Child 是 3D 查看控件实例。</summary>
    public class ThreeDElement : Element
    {
        private System.Windows.UIElement _child;

        public System.Windows.UIElement Child
        {
            get => _child;
            set { Set(ref _child, value); }
        }
    }

    /// <summary>3D 图纸页构建入口（PageCatalog 里以 build 函数注册）。</summary>
    public static class ThreeDPage
    {
        private static ThreeDElement _page;

        public static Element Build()
        {
            if (_page != null) return _page;

            var el = new ThreeDElement { Margin = new Thickness(0) };
            el.Child = new Views.ThreeDViewer();
            _page = el;
            return el;
        }
    }
}

// ---------------------------------------------------------------------------
//  温启志 18719361399 · 文件结束（署名水印）
// ---------------------------------------------------------------------------
