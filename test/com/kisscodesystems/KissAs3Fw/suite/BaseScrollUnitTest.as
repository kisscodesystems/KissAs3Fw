/**
 * This class is a part of the KissAs3Fw ActionScript framework.
 * See the header comment lines of the
 * com.kisscodesystems.KissAs3Fw.Application
 * The whole framework is available at:
 * https://github.com/kisscodesystems/KissAs3Fw
 * Demo applications:
 * https://github.com/kisscodesystems/KissAs3Dm
 *
 * DESCRIPTION:
 * BaseScrollUnitTest
 * Checks the BaseScroll of the framework.
 *
 * MAIN FEATURES:
 * - the dimensions of the scrolled content are independent of the ones of the scroll
 * - the position of the content is clamped between the edges of the scroll
 * - the two directions can be enabled, quantized and hidden one by one
 * - a thrown content glides only where it can move: a content not bigger than the scroll,
 *   or one standing at the edge it is thrown towards, does not start a glide at all
 * - a side strip takes the mouse and is displayed only while its direction has something
 *   to be scrolled, and the edge insets keep the ends of the content out from under the
 *   live strips
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.base.BaseScroll;
  import com.kisscodesystems.KissAs3Fw.base.BaseSprite;
  import com.kisscodesystems.KissAs3Fw.enum.EnumBaseShapeTypes;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextTypes;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  import flash.display.DisplayObjectContainer;
  import flash.events.Event;
  import flash.events.MouseEvent;
  import flash.utils.getQualifiedClassName;
  import flash.utils.getTimer;
  public class BaseScrollUnitTest extends BaseUnitTest
  {
    // the number of the glides started by the fling below
    private var glidesStarted:int = 0;
    private var edgeInsetsChangedCount:int = 0;
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function BaseScrollUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "BaseScroll";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      const baseScroll:BaseScroll = new BaseScroll(application);
      addTested(baseScroll);
      // the parts of a fresh scroll are all there
      assertNotNull("getContent of a fresh BaseScroll", baseScroll.getContent());
      assertNotNull("getMask of a fresh BaseScroll", baseScroll.getMask());
      assertNotNull("getMover of a fresh BaseScroll", baseScroll.getMover());
      assertFalse("getScrolled of a fresh BaseScroll", baseScroll.getScrolled());
      assertFalse("getResizable of a fresh BaseScroll", baseScroll.getResizable());
      // a press on the scroll is handed over to the contents around it by default, and the
      // switch of it reaches the middle and every side of the scroll: the five navigations
      // and the movers of them at the very least
      assertTrue("getMoversHandPressesOver of a fresh BaseScroll", baseScroll.getMoversHandPressesOver());
      const keepingBefore:int = countSpritesKeepingPresses(baseScroll);
      baseScroll.setMoversHandPressesOver(false);
      assertFalse("getMoversHandPressesOver after setMoversHandPressesOver(false)", baseScroll.getMoversHandPressesOver());
      assertFalse("the mover of the middle keeps its presses", baseScroll.getMover().mouseDownForScrollingEnabled);
      assertTrue("every navigation keeps its presses, the four sides as well"
        , countSpritesKeepingPresses(baseScroll) >= keepingBefore + 10);
      baseScroll.setMoversHandPressesOver(true);
      assertTrue("getMoversHandPressesOver after setMoversHandPressesOver(true)", baseScroll.getMoversHandPressesOver());
      assertEquals("every navigation hands its presses over again", keepingBefore, countSpritesKeepingPresses(baseScroll));
      // the dimensions of the scroll, the mask follows them
      baseScroll.setDwh(300, 200);
      assertEquals("getDw after setDwh", expectedDw(300), baseScroll.getDw());
      assertEquals("getDh after setDwh", expectedDh(200), baseScroll.getDh());
      // the mask of a scroll sits inside the frame of it, inset by the line thickness of
      // the application on every side, so that frame stays visible around the content
      const maskInset:int = 2 * application.getDynamicsConfig().getAppLineThickness();
      assertEquals("the width of the mask"
        , baseScroll.getDw() - maskInset, baseScroll.getMask().getDw());
      assertEquals("the height of the mask"
        , baseScroll.getDh() - maskInset, baseScroll.getMask().getDh());
      // the dimensions of the scrolled content are independent of the ones of the scroll
      baseScroll.setDwhContent(1000, 800);
      assertEquals("getDwContent after setDwhContent", 1000, baseScroll.getDwContent());
      assertEquals("getDhContent after setDwhContent", 800, baseScroll.getDhContent());
      assertEquals("the dimensions of the scroll are untouched", expectedDw(300), baseScroll.getDw());
      baseScroll.setDwContent(1200);
      assertEquals("getDwContent after setDwContent", 1200, baseScroll.getDwContent());
      baseScroll.setDhContent(900);
      assertEquals("getDhContent after setDhContent", 900, baseScroll.getDhContent());
      // the position of the content is clamped between the edges of the scroll: without the
      // edge insets those are the edges of the content itself, see runEdgeInsetsTests
      assertTrue("getEdgeInsetsEnabled of a fresh BaseScroll", baseScroll.getEdgeInsetsEnabled());
      baseScroll.setEdgeInsetsEnabled(false);
      assertFalse("getEdgeInsetsEnabled after setEdgeInsetsEnabled(false)", baseScroll.getEdgeInsetsEnabled());
      assertEquals("getEdgeInsetDw without the edge insets", 0, baseScroll.getEdgeInsetDw());
      assertEquals("getEdgeInsetDh without the edge insets", 0, baseScroll.getEdgeInsetDh());
      baseScroll.setContentPosition(0, 0, false);
      assertEquals("the content x after a set to the origin", 0, baseScroll.getCxContent());
      assertEquals("the content y after a set to the origin", 0, baseScroll.getCyContent());
      baseScroll.setContentPosition(1000, 1000, false);
      assertEquals("the content x is never above zero", 0, baseScroll.getCxContent());
      assertEquals("the content y is never above zero", 0, baseScroll.getCyContent());
      baseScroll.setContentPosition(-100000, -100000, true);
      assertEquals("the content x is clamped to the right edge"
        , baseScroll.getDw() - baseScroll.getDwContent(), baseScroll.getCxContent());
      assertEquals("the content y is clamped to the bottom edge"
        , baseScroll.getDh() - baseScroll.getDhContent(), baseScroll.getCyContent());
      // the position comes back as a factor of the scrollable distance as well
      baseScroll.setContentPosition(0, 0, false);
      assertEquals("calcFactorToBeSetH at the origin", 0, baseScroll.calcFactorToBeSetH());
      assertEquals("calcFactorToBeSetV at the origin", 0, baseScroll.calcFactorToBeSetV());
      baseScroll.setEdgeInsetsEnabled(true);
      assertTrue("getEdgeInsetsEnabled after setEdgeInsetsEnabled(true)", baseScroll.getEdgeInsetsEnabled());
      // the two directions can be enabled one by one
      assertTrue("getEnabledHorizontal of a fresh BaseScroll", baseScroll.getEnabledHorizontal());
      assertTrue("getEnabledVertical of a fresh BaseScroll", baseScroll.getEnabledVertical());
      baseScroll.setEnabledHorizontal(false);
      assertFalse("getEnabledHorizontal after setEnabledHorizontal(false)"
        , baseScroll.getEnabledHorizontal());
      baseScroll.setEnabledVertical(false);
      assertFalse("getEnabledVertical after setEnabledVertical(false)", baseScroll.getEnabledVertical());
      baseScroll.setEnabledHorizontal(true);
      baseScroll.setEnabledVertical(true);
      // a scroll has something to be scrolled when its content is bigger than itself in a
      // direction that is enabled: a content that fits into it stays where it is
      assertTrue("hasSomethingToScroll with a content bigger in both directions"
        , baseScroll.hasSomethingToScroll());
      baseScroll.setDwhContent(baseScroll.getDw(), 900);
      assertTrue("hasSomethingToScroll with a content that is only taller"
        , baseScroll.hasSomethingToScroll());
      baseScroll.setEnabledVertical(false);
      assertFalse("hasSomethingToScroll when the only bigger direction is switched off"
        , baseScroll.hasSomethingToScroll());
      baseScroll.setEnabledVertical(true);
      baseScroll.setDwhContent(baseScroll.getDw(), baseScroll.getDh());
      assertFalse("hasSomethingToScroll with a content that fits", baseScroll.hasSomethingToScroll());
      baseScroll.setDwhContent(1200, 900);
      // the scrolling can be quantized, so that it stops at the edges of the rows
      assertFalse("getQuantizedHorizontal of a fresh BaseScroll", baseScroll.getQuantizedHorizontal());
      assertFalse("getQuantizedVertical of a fresh BaseScroll", baseScroll.getQuantizedVertical());
      baseScroll.setQuantizedHorizontal(true);
      assertTrue("getQuantizedHorizontal after setQuantizedHorizontal(true)"
        , baseScroll.getQuantizedHorizontal());
      baseScroll.setQuantizedVertical(true);
      assertTrue("getQuantizedVertical after setQuantizedVertical(true)"
        , baseScroll.getQuantizedVertical());
      baseScroll.setQuantizedHorizontal(false);
      baseScroll.setQuantizedVertical(false);
      // every one of the four navigation bars can be hidden on its own
      baseScroll.hideNavigationTop(true);
      assertTrue("isHiddenNavigationTop after hideNavigationTop(true)"
        , baseScroll.isHiddenNavigationTop());
      baseScroll.hideNavigationBottom(true);
      assertTrue("isHiddenNavigationBottom after hideNavigationBottom(true)"
        , baseScroll.isHiddenNavigationBottom());
      baseScroll.hideNavigationLeft(true);
      assertTrue("isHiddenNavigationLeft after hideNavigationLeft(true)"
        , baseScroll.isHiddenNavigationLeft());
      baseScroll.hideNavigationRight(true);
      assertTrue("isHiddenNavigationRight after hideNavigationRight(true)"
        , baseScroll.isHiddenNavigationRight());
      baseScroll.hideNavigationTop(false);
      assertFalse("isHiddenNavigationTop after hideNavigationTop(false)"
        , baseScroll.isHiddenNavigationTop());
      baseScroll.hideNavigationBottom(false);
      baseScroll.hideNavigationLeft(false);
      baseScroll.hideNavigationRight(false);
      // a center only scroll hides all the four bars at once and lets its center area cover
      // its whole surface, so that nothing of the content is taken away by a margin
      assertFalse("getCenterOnly of a fresh BaseScroll", baseScroll.getCenterOnly());
      baseScroll.setCenterOnly(true);
      assertTrue("getCenterOnly after setCenterOnly(true)", baseScroll.getCenterOnly());
      assertTrue("isHiddenNavigationTop of a center only BaseScroll"
        , baseScroll.isHiddenNavigationTop());
      assertTrue("isHiddenNavigationBottom of a center only BaseScroll"
        , baseScroll.isHiddenNavigationBottom());
      assertTrue("isHiddenNavigationLeft of a center only BaseScroll"
        , baseScroll.isHiddenNavigationLeft());
      assertTrue("isHiddenNavigationRight of a center only BaseScroll"
        , baseScroll.isHiddenNavigationRight());
      assertEquals("the drawn width of the mover of a center only BaseScroll"
        , baseScroll.getDw(), int(baseScroll.getMover().width));
      assertEquals("the drawn height of the mover of a center only BaseScroll"
        , baseScroll.getDh(), int(baseScroll.getMover().height));
      baseScroll.setCenterOnly(false);
      assertFalse("getCenterOnly after setCenterOnly(false)", baseScroll.getCenterOnly());
      assertFalse("isHiddenNavigationTop after setCenterOnly(false)"
        , baseScroll.isHiddenNavigationTop());
      assertTrue("the mover of a scroll of bars is narrower than that scroll"
        , int(baseScroll.getMover().width) < baseScroll.getDw());
      // the wheel turned over the middle of a scroll of bars scrolls its content as well,
      // one row per notch, towards the end when it is turned downwards
      baseScroll.setDwhContent(1200, 900);
      baseScroll.setContentPosition(0, 0, false);
      const rowHeight:int = application.getDynamicsConfig().getTextFieldHeight(EnumTextTypes.TEXT_TYPE_BRIGHT());
      baseScroll.getMover().dispatchEvent(new MouseEvent(MouseEvent.MOUSE_OVER));
      baseScroll.getMover().dispatchEvent(new MouseEvent(MouseEvent.MOUSE_WHEEL, true, false, 0, 0, null, false, false, false, false, -2));
      assertEquals("the wheel over the middle scrolls the content down by two rows", -2 * rowHeight, baseScroll.getCyContent());
      baseScroll.getMover().dispatchEvent(new MouseEvent(MouseEvent.MOUSE_WHEEL, true, false, 0, 0, null, false, false, false, false, 1));
      assertEquals("the wheel turned back scrolls the content up by one row", -rowHeight, baseScroll.getCyContent());
      baseScroll.getMover().dispatchEvent(new MouseEvent(MouseEvent.MOUSE_OUT));
      baseScroll.setContentPosition(0, 0, false);
      // the scrolled flag tells whether the one using it is dragging the content right now
      baseScroll.setScrolled(true);
      assertTrue("getScrolled after setScrolled(true)", baseScroll.getScrolled());
      baseScroll.setScrolled(false);
      assertFalse("getScrolled after setScrolled(false)", baseScroll.getScrolled());
      // the resizer handle in the bottom right corner
      baseScroll.setResizable(true);
      assertTrue("getResizable after setResizable(true)", baseScroll.getResizable());
      baseScroll.setResizable(false);
      assertFalse("getResizable after setResizable(false)", baseScroll.getResizable());
      // the frame of the scroll is drawn by the type and the alpha it has been given
      baseScroll.setShapeFrameType(EnumBaseShapeTypes.BASE_SHAPE_TYPE_PRESSED());
      baseScroll.setShapeFrameBackgroundAlpha(0.5);
      baseScroll.setShapeFrameType(EnumBaseShapeTypes.BASE_SHAPE_TYPE_FLAT());
      // and it can be hidden completely
      assertTrue("getShapeFrameVisible of a fresh BaseScroll", baseScroll.getShapeFrameVisible());
      baseScroll.setShapeFrameVisible(false);
      assertFalse("getShapeFrameVisible after setShapeFrameVisible(false)", baseScroll.getShapeFrameVisible());
      baseScroll.setShapeFrameVisible(true);
      assertTrue("getShapeFrameVisible after setShapeFrameVisible(true)", baseScroll.getShapeFrameVisible());
      // the dragging can be started from the outside, a null event starts nothing
      baseScroll.mouseDown(null);
      // the enabled state reaches every navigation bar of the scroll
      baseScroll.setEnabled(false);
      assertFalse("getEnabled after setEnabled(false)", baseScroll.getEnabled());
      baseScroll.setEnabled(true);
      assertTrue("getEnabled after setEnabled(true)", baseScroll.getEnabled());
      runBaseSpriteTests(baseScroll);
      removeTested(baseScroll);
      // a scroll can be built with a dummy content in it as well
      const withDummy:BaseScroll = new BaseScroll(application, true);
      addTested(withDummy);
      withDummy.setDwh(200, 150);
      assertNotNull("the content of the BaseScroll built with a dummy", withDummy.getContent());
      removeTested(withDummy);
      // a thrown content glides only where it can move: a glide that stops on its very first
      // frame switches the bitmap caching of the content on and off for that single frame,
      // and the runtime loses the drawing of that content then
      const thrown:BaseScroll = new BaseScroll(application);
      addTested(thrown);
      thrown.setDwh(300, 200);
      thrown.setDwhContent(100, 50);
      assertFalse("a fling of a content smaller than the scroll starts no glide", flingStartsGlide(thrown, -40, -30));
      assertFalse("a fling of a content smaller than the scroll starts no glide, the other way", flingStartsGlide(thrown, 40, 30));
      assertEquals("the smaller content stays at the left edge", 0, thrown.getCxContent());
      assertEquals("the smaller content stays at the top edge", 0, thrown.getCyContent());
      thrown.setDwhContent(1000, 800);
      thrown.setContentPosition(0, 0, false);
      assertFalse("a fling into the edge the content stands at starts no glide", flingStartsGlide(thrown, 40, 30));
      assertTrue("a fling away from that edge starts a glide", flingStartsGlide(thrown, -40, -30));
      thrown.setContentPosition(-350, -300, false);
      assertTrue("a fling from the middle of the content starts a glide", flingStartsGlide(thrown, 40, 30));
      removeTested(thrown);
      runEdgeInsetsTests();
    }
    /**
     * Checks the side strips and the edge insets: a strip takes the mouse only while its
     * direction has something to be scrolled, and the ends of the content are kept out from
     * under the strips taking the mouse, by the width of a strip.
     */
    private function runEdgeInsetsTests():void
    {
      const strip:int = application.getDynamicsConfig().getTextFieldHeight(EnumTextTypes.TEXT_TYPE_BRIGHT());
      const scroll:BaseScroll = new BaseScroll(application);
      addTested(scroll);
      scroll.setDwh(300, 200);
      edgeInsetsChangedCount = 0;
      scroll.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_EDGE_INSETS_CHANGED(), edgeInsetsChanged);
      // a content that fits: no strip takes the mouse, nothing is inset
      scroll.setDwhContent(200, 100);
      assertFalse("a strip of a fitting content takes no mouse", anyStripTakesMouse(scroll, "TopNavigation")
        || anyStripTakesMouse(scroll, "BottomNavigation") || anyStripTakesMouse(scroll, "LeftNavigation")
        || anyStripTakesMouse(scroll, "RightNavigation"));
      assertFalse("a strip of a fitting content is not displayed", anyStripVisible(scroll, "TopNavigation")
        || anyStripVisible(scroll, "BottomNavigation") || anyStripVisible(scroll, "LeftNavigation")
        || anyStripVisible(scroll, "RightNavigation"));
      assertEquals("getEdgeInsetDw of a fitting content", 0, scroll.getEdgeInsetDw());
      assertEquals("getEdgeInsetDh of a fitting content", 0, scroll.getEdgeInsetDh());
      assertFalse("hasSomethingToScroll of a fitting content", scroll.hasSomethingToScroll());
      // a taller content: the left and the right strips take the mouse and keep the content
      // out from under themselves, the content moves in by the width of a strip
      scroll.setDhContent(400);
      assertTrue("the left strip of a taller content takes the mouse", anyStripTakesMouse(scroll, "LeftNavigation"));
      assertTrue("the right strip of a taller content takes the mouse", anyStripTakesMouse(scroll, "RightNavigation"));
      assertFalse("the top strip of a content not wider than the scroll takes no mouse", anyStripTakesMouse(scroll, "TopNavigation"));
      assertTrue("the left strip of a taller content is displayed", anyStripVisible(scroll, "LeftNavigation"));
      assertTrue("the right strip of a taller content is displayed", anyStripVisible(scroll, "RightNavigation"));
      assertFalse("the top strip of a content not wider than the scroll is not displayed", anyStripVisible(scroll, "TopNavigation"));
      assertFalse("the bottom strip of a content not wider than the scroll is not displayed", anyStripVisible(scroll, "BottomNavigation"));
      assertEquals("getEdgeInsetDw of a taller content", strip, scroll.getEdgeInsetDw());
      assertEquals("getEdgeInsetDh of a taller content", 0, scroll.getEdgeInsetDh());
      assertEquals("the content moves in by the inset", strip, scroll.getCxContent());
      assertEquals("getMaxCxContent with the inset", strip, scroll.getMaxCxContent());
      assertEquals("one edge insets changed event", 1, edgeInsetsChangedCount);
      // the bottom end of the content
      scroll.setContentPosition(0, -100000, false);
      assertEquals("the bottom end of the taller content", scroll.getDh() - 400, scroll.getCyContent());
      assertEquals("calcFactorToBeSetV at the bottom end", 1, scroll.calcFactorToBeSetV());
      // a content that is wider than the room left between the left and the right strips,
      // but not wider than the scroll: the insets make it scrollable horizontally as well,
      // so the top and the bottom strips take the mouse and inset the content too
      scroll.setDwContent(300 - strip);
      assertTrue("the top strip takes the mouse once the inset content is too wide", anyStripTakesMouse(scroll, "TopNavigation"));
      assertTrue("the top strip is displayed once the inset content is too wide", anyStripVisible(scroll, "TopNavigation"));
      assertEquals("getEdgeInsetDh of the inset content too wide", strip, scroll.getEdgeInsetDh());
      assertEquals("the bottom end keeps its place to the end", scroll.getDh() - 400 - strip, scroll.getCyContent());
      assertEquals("getMinCyContent with the inset", scroll.getDh() - 400 - strip, scroll.getMinCyContent());
      assertEquals("getMinCxContent with the inset", scroll.getDw() - scroll.getDwContent() - strip, scroll.getMinCxContent());
      // without the edge insets the strips still take the mouse, but nothing is inset
      scroll.setEdgeInsetsEnabled(false);
      assertEquals("getEdgeInsetDw without the edge insets", 0, scroll.getEdgeInsetDw());
      assertEquals("getEdgeInsetDh without the edge insets", 0, scroll.getEdgeInsetDh());
      assertTrue("the left strip takes the mouse without the edge insets", anyStripTakesMouse(scroll, "LeftNavigation"));
      assertFalse("the top strip of a content fitting without the insets takes no mouse", anyStripTakesMouse(scroll, "TopNavigation"));
      scroll.setEdgeInsetsEnabled(true);
      // a quantized direction is paged by the pages of the content, so it has no insets
      scroll.setQuantizedHorizontal(true);
      assertEquals("getEdgeInsetDw of a quantized horizontal direction", 0, scroll.getEdgeInsetDw());
      scroll.setQuantizedHorizontal(false);
      // a center only scroll has no strip at all
      scroll.setCenterOnly(true);
      assertEquals("getEdgeInsetDw of a center only scroll", 0, scroll.getEdgeInsetDw());
      assertEquals("getEdgeInsetDh of a center only scroll", 0, scroll.getEdgeInsetDh());
      assertFalse("the left strip of a center only scroll takes no mouse", anyStripTakesMouse(scroll, "LeftNavigation"));
      scroll.setCenterOnly(false);
      assertTrue("the left strip takes the mouse again", anyStripTakesMouse(scroll, "LeftNavigation"));
      // the content fitting again: the insets are gone, the content is back at its origin
      scroll.setDwhContent(200, 100);
      assertEquals("getEdgeInsetDw after the content fits again", 0, scroll.getEdgeInsetDw());
      assertFalse("the left strip is not displayed after the content fits again", anyStripVisible(scroll, "LeftNavigation"));
      assertFalse("the top strip is not displayed after the content fits again", anyStripVisible(scroll, "TopNavigation"));
      assertEquals("the content x after the content fits again", 0, scroll.getCxContent());
      assertEquals("the content y after the content fits again", 0, scroll.getCyContent());
      scroll.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_EDGE_INSETS_CHANGED(), edgeInsetsChanged);
      removeTested(scroll);
    }
    /**
     * Tells whether the side strip of the given class of the given scroll takes the mouse.
     * The strips are internal classes of the scroll, so they are found by their class name.
     * @param scroll the scroll the strip is looked for in
     * @param stripClassName the class name of the strip, TopNavigation for example
     */
    private function anyStripTakesMouse(scroll:BaseScroll, stripClassName:String):Boolean
    {
      for (var i:int = 0; i < scroll.numChildren; i++)
      {
        const child:Object = scroll.getChildAt(i);
        if (getQualifiedClassName(child).indexOf(stripClassName) != -1)
        {
          return child.mouseEnabled && child.mouseChildren;
        }
      }
      return false;
    }
    /**
     * Tells whether the side strip of the given class of the given scroll is displayed:
     * a strip having nothing to scroll is hidden, its page circles are not drawn.
     * @param scroll the scroll the strip is looked for in
     * @param stripClassName the class name of the strip, TopNavigation for example
     */
    private function anyStripVisible(scroll:BaseScroll, stripClassName:String):Boolean
    {
      for (var i:int = 0; i < scroll.numChildren; i++)
      {
        const child:Object = scroll.getChildAt(i);
        if (getQualifiedClassName(child).indexOf(stripClassName) != -1)
        {
          return child.visible;
        }
      }
      return false;
    }
    /**
     * Counts the edge insets changed events of the tested scroll.
     * @param e the edge insets changed event
     */
    private function edgeInsetsChanged(e:Event):void
    {
      edgeInsetsChangedCount++;
    }
    /**
     * Throws the content of the given scroll the way a finger does: presses the center area,
     * moves it by the given steps a few milliseconds apart and lifts it right after the last
     * one, so the release has a speed. Tells whether a glide has been started by that fling.
     * @param scroll the scroll to be thrown, standing on the stage
     * @param dx the horizontal step of the finger
     * @param dy the vertical step of the finger
     */
    private function flingStartsGlide(scroll:BaseScroll, dx:int, dy:int):Boolean
    {
      glidesStarted = 0;
      scroll.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CONTENT_CACHE_BEGIN(), glideStarted);
      const mover:BaseSprite = scroll.getMover();
      mover.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_OVER));
      mover.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_DOWN));
      for (var i:int = 1; i <= 4; i++)
      {
        const stepStart:int = getTimer();
        while (getTimer() - stepStart < 20)
        {
        }
        mover.x = dx * i;
        mover.y = dy * i;
        application.stage.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_MOVE));
      }
      // a glide started here is stopped by the press of the next fling, or by the destroy
      application.stage.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP));
      scroll.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_CONTENT_CACHE_BEGIN(), glideStarted);
      return glidesStarted > 0;
    }
    /**
     * Returns the number of the sprites standing inside the given container, at any depth,
     * that keep their presses instead of handing them over to the contents around them.
     * @param container the container the sprites are counted in
     */
    private function countSpritesKeepingPresses(container:DisplayObjectContainer):int
    {
      var count:int = 0;
      for (var i:int = 0; i < container.numChildren; i++)
      {
        if (container.getChildAt(i) is BaseSprite)
        {
          if (!BaseSprite(container.getChildAt(i)).mouseDownForScrollingEnabled)
          {
            count++;
          }
          count += countSpritesKeepingPresses(BaseSprite(container.getChildAt(i)));
        }
      }
      return count;
    }
    /**
     * Counts a glide started by the fling.
     * @param e the content cache begin event of the scroll
     */
    private function glideStarted(e:Event):void
    {
      glidesStarted++;
    }
    /**
     * Frees everything this suite holds.
     */
    override public function destroy():void
    {
      // 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher()
      // 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.
      // 3: call the super destroy.
      super.destroy();
      // 4: every reference and value should be reset to null, 0 or false.
    }
  }
}
