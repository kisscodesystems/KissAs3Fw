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
 * ToastManagerUnitTest
 * Checks the ToastManager of the framework.
 *
 * MAIN FEATURES:
 * - the application has a manager of the toasts of its own, and that one is left alone:
 *   every toast of this suite is displayed by a manager built here
 * - a message without a code, of an unknown type or of a negative timeout is refused
 * - every message is a new toast on the very top of the application, the older ones stay
 * - the layer of the toasts stays the topmost child of the stage: the application, an
 *   object added to the application or to the stage later (the way a fullscreen picture
 *   is opened) and the tracer brought up stay under the toasts, and a new toast puts that
 *   layer back onto the top of the stage after anything has been raised over it
 * - the default close timeout, and the close button of a message of a zero one
 * - the toasts stand in the right bottom corner, the newest one at the bottom, and the
 *   ones left move down when one of them is closed
 * - the closing of one toast, of every toast, and by the close button of a toast
 * - the destroy of the manager frees up the toasts it still displays
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumToastTypes;
  import com.kisscodesystems.KissAs3Fw.manager.ToastManager;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonLink;
  import com.kisscodesystems.KissAs3Fw.ui.Toast;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  import flash.display.Sprite;
  import flash.events.Event;
  public class ToastManagerUnitTest extends BaseUnitTest
  {
    private var toastManager:ToastManager = null;
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function ToastManagerUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "ToastManager";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      assertNotNull("the application has a manager of the toasts", application.getToastManager());
      assertEquals("the default close timeout is four seconds", 4000, ToastManager.DEFAULT_CLOSE_TIMEOUT);
      toastManager = new ToastManager(application);
      runRefusalTests();
      runShowingTests();
      runLayerTests();
      runClosingTests();
      runDestroyTests();
    }
    /**
     * Checks the messages that are refused: nothing is displayed of them.
     */
    private function runRefusalTests():void
    {
      assertNull("a message without a code is refused", toastManager.showToast("", EnumToastTypes.TOAST_INFO()));
      assertNull("a message of a null code is refused", toastManager.showToast(null, EnumToastTypes.TOAST_INFO()));
      assertNull("a message of an unknown type is refused", toastManager.showToast("Kiss", "nothing"));
      assertNull("a message of a negative timeout is refused", toastManager.showToast("Kiss", EnumToastTypes.TOAST_INFO(), -1));
      assertEquals("no refused message is displayed", 0, toastManager.getNumOfToasts());
    }
    /**
     * Checks the displaying of two messages: both of them stand on the top of the
     * application at the same time, the newer one under the older one.
     */
    private function runShowingTests():void
    {
      const margin:int = application.getDynamicsConfig().getAppMargin();
      const first:Toast = toastManager.showToast("Kiss Code Systems", EnumToastTypes.TOAST_INFO());
      assertNotNull("a message is displayed", first);
      assertEquals("the message code of the toast", "Kiss Code Systems", first.getMessageCode());
      assertEquals("the message type of the toast", EnumToastTypes.TOAST_INFO(), first.getMessageType());
      assertEquals("the close timeout of the toast is the default one"
        , ToastManager.DEFAULT_CLOSE_TIMEOUT, first.getCloseTimeout());
      assertFalse("a toast closing by time has no close button", first.hasCloseButton());
      assertTrue("the toast is displayed", first.stage != null);
      assertEquals("the toast stands on the layer of the toasts", application.getToastLayer(), first.parent);
      assertEquals("the layer of the toasts stands on the stage", application.stage, application.getToastLayer().parent);
      assertEquals("the layer of the toasts stands on the very top of the stage"
        , application.stage.numChildren - 1, application.stage.getChildIndex(application.getToastLayer()));
      assertEquals("the toast takes the maximum width of the manager", toastManager.getToastMaxWidth(), first.getMaxWidth());
      assertEquals("the maximum width of a toast belongs to the mode of the application"
        , application.getDynamicsConfig().weAreInDesktopMode()
          ? int(application.getDw() / 2) : application.getDw() - 2 * margin
        , toastManager.getToastMaxWidth());
      assertEquals("the right of the toast is one margin away from the right of the application"
        , application.getDw() - margin, first.getCx(true));
      assertEquals("the bottom of the toast is one margin away from the bottom of the application"
        , application.getDh() - margin, first.getCy(true));
      const second:Toast = toastManager.showToast("Kiss Code Systems", EnumToastTypes.TOAST_ERROR(), 0);
      assertNotNull("a second message is displayed", second);
      assertFalse("the second message is a new toast", first == second);
      assertEquals("two toasts are displayed", 2, toastManager.getNumOfToasts());
      assertTrue("the first toast stays", first.parent == application.getToastLayer());
      assertTrue("a toast of a zero timeout has a close button", second.hasCloseButton());
      assertEquals("the newer toast stands over the older one in depth"
        , application.getToastLayer().numChildren - 1, application.getToastLayer().getChildIndex(second));
      assertEquals("the newer toast stands at the bottom", application.getDh() - margin, second.getCy(true));
      assertEquals("the older toast moves up over the newer one", second.getCy() - margin, first.getCy(true));
      const toasts:Array = toastManager.getToasts();
      assertEquals("getToasts answers both toasts", 2, toasts.length);
      assertEquals("getToasts answers the oldest toast first", first, toasts[0]);
      assertEquals("getToasts answers the newest toast last", second, toasts[1]);
      toasts.splice(0);
      assertEquals("the array of getToasts is a copy", 2, toastManager.getNumOfToasts());
    }
    /**
     * Checks that the layer of the toasts stays the topmost child of the stage, whatever
     * is added to the application or to the stage, or raised on them, after a toast is
     * displayed.
     */
    private function runLayerTests():void
    {
      const layer:Sprite = application.getToastLayer();
      assertEquals("the layer of the toasts is built once", layer, application.getToastLayer());
      assertFalse("the layer of the toasts catches no click itself", layer.mouseEnabled);
      const toast:Toast = toastManager.showToast("Kiss Code Systems", EnumToastTypes.TOAST_INFO(), 0);
      const later:Sprite = new Sprite();
      const onStage:Sprite = new Sprite();
      const onStageAt:Sprite = new Sprite();
      try
      {
        assertEquals("the layer of the toasts stands on the stage", application.stage, layer.parent);
        assertTrue("the application stands under the toasts"
          , application.stage.getChildIndex(application) < application.stage.getChildIndex(layer));
        application.addChild(later);
        assertTopmost("a child added to the application later stays under the toasts", layer);
        application.setChildIndex(later, application.numChildren - 1);
        application.tracerUp();
        assertTopmost("a child raised on the application, and the tracer brought up, stay under the toasts", layer);
        application.stage.addChild(onStage);
        assertTopmost("a child added to the stage later, the way a fullscreen picture is opened, stays under the toasts", layer);
        assertEquals("that child stands right under the layer of the toasts"
          , application.stage.numChildren - 2, application.stage.getChildIndex(onStage));
        application.stage.addChildAt(onStageAt, application.stage.numChildren);
        assertTopmost("a child added at the top index of the stage stays under the toasts", layer);
        // raising or swapping on the stage tells nothing to anybody: the next toast puts
        // the layer back onto the top
        application.stage.setChildIndex(onStage, application.stage.numChildren - 1);
        const next:Toast = toastManager.showToast("Kiss Code Systems", EnumToastTypes.TOAST_INFO(), 0);
        assertTopmost("a new toast puts its layer back over a child raised on the stage", layer);
        if (next != null)
        {
          toastManager.closeToast(next);
        }
        assertTrue("the toast still stands on the layer of the toasts", toast != null && toast.parent == layer);
      }
      finally
      {
        for each (var child:Sprite in [later, onStage, onStageAt])
        {
          if (child.parent != null)
          {
            child.parent.removeChild(child);
          }
        }
        // the toasts of runShowingTests stay for runClosingTests
        if (toast != null)
        {
          toastManager.closeToast(toast);
        }
      }
    }
    /**
     * Asserts that the given layer of the toasts is the topmost child of the stage.
     * @param message the message of the assertion
     * @param layer the layer of the toasts
     */
    private function assertTopmost(message:String, layer:Sprite):void
    {
      assertEquals(message, application.stage.numChildren - 1, application.stage.getChildIndex(layer));
    }
    /**
     * Checks the closing of the toasts: one by the manager, one by its own close button
     * and every one of them at once.
     */
    private function runClosingTests():void
    {
      const margin:int = application.getDynamicsConfig().getAppMargin();
      const first:Toast = Toast(toastManager.getToasts()[0]);
      const second:Toast = Toast(toastManager.getToasts()[1]);
      toastManager.closeToast(first);
      assertEquals("one toast is left after closeToast", 1, toastManager.getNumOfToasts());
      assertFalse("the closed toast is taken off the application", first.parent != null);
      assertEquals("the toast left stays at the bottom", application.getDh() - margin, second.getCy(true));
      const third:Toast = toastManager.showToast("Kiss Code Systems", EnumToastTypes.TOAST_WARNING());
      assertEquals("the newest toast stands at the bottom again", application.getDh() - margin, third.getCy(true));
      const buttonLink:ButtonLink = findElementOfClass(second, ButtonLink) as ButtonLink;
      buttonLink.getBaseEventDispatcher().dispatchEvent(new Event(EnumEvents.EVENT_CLICK()));
      assertEquals("the close button of a toast closes it", 1, toastManager.getNumOfToasts());
      assertFalse("the toast closed by its button is taken off the application", second.parent != null);
      assertEquals("the toast left moves down", application.getDh() - margin, third.getCy(true));
      // a toast of another owner is not touched at all
      const foreign:Toast = new Toast(application);
      toastManager.closeToast(foreign);
      assertFalse("a toast of another owner is not closed", foreign.getClosed());
      foreign.destroy();
      toastManager.showToast("Kiss", EnumToastTypes.TOAST_INFO(), 0);
      toastManager.showToast("Code", EnumToastTypes.TOAST_INFO());
      assertEquals("three toasts are displayed", 3, toastManager.getNumOfToasts());
      toastManager.closeAllToasts();
      assertEquals("no toast is left after closeAllToasts", 0, toastManager.getNumOfToasts());
      assertFalse("closeAllToasts takes the toasts off the application", third.parent != null);
    }
    /**
     * Checks the destroy of the manager: the toasts still displayed are freed up.
     */
    private function runDestroyTests():void
    {
      const first:Toast = toastManager.showToast("Kiss", EnumToastTypes.TOAST_INFO());
      const second:Toast = toastManager.showToast("Code", EnumToastTypes.TOAST_INFO(), 0);
      toastManager.destroy();
      toastManager = null;
      assertFalse("the destroy of the manager takes its first toast away", first.parent != null);
      assertFalse("the destroy of the manager takes its second toast away", second.parent != null);
      assertNull("the destroy of the manager frees up its toasts", first.getBaseEventDispatcher());
    }
  }
}
