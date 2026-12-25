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
 * ToastUnitTest
 * Checks the Toast component, one message of the ToastManager.
 *
 * MAIN FEATURES:
 * - the message code, the message type and the emoji belonging to that type
 * - the close timeout: only a toast of a zero one has the close button and hears the mouse
 * - the maximum width breaking a long text into several lines
 * - the dimensions of a toast come from its content only
 * - the closing by the close button dispatches the closed event once only, until a new
 *   close timeout opens the toast again
 * - the closing by time is not waited for: every suite runs inside one single frame
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEmojis;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumToastTypes;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonLink;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import com.kisscodesystems.KissAs3Fw.ui.Toast;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  import flash.events.Event;
  public class ToastUnitTest extends BaseUnitTest
  {
    // the closed events the toast under test has dispatched
    private var closedCount:int = 0;
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function ToastUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "Toast";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      const toast:Toast = new Toast(application);
      addTested(toast);
      runDefaultTests(toast);
      runMessageTests(toast);
      runCloseTimeoutTests(toast);
      runMaxWidthTests(toast);
      runBaseSpriteTests(toast);
      runClosingTests(toast);
      removeTested(toast);
    }
    /**
     * Checks a toast that has just been built: an information without a text, closing by
     * nothing at all, without a close button.
     * @param toast the toast under test
     */
    private function runDefaultTests(toast:Toast):void
    {
      assertEquals("the message code of a new toast", "", toast.getMessageCode());
      assertEquals("the message type of a new toast", EnumToastTypes.TOAST_INFO(), toast.getMessageType());
      assertEquals("the close timeout of a new toast", 0, toast.getCloseTimeout());
      assertEquals("the maximum width of a new toast", 0, toast.getMaxWidth());
      assertFalse("a new toast has no close button", toast.hasCloseButton());
      assertFalse("a new toast is not closed", toast.getClosed());
      assertEquals("the emoji of a new toast", EnumEmojis.symbols_information_source(), getTextLabel(toast).getEmojiType());
    }
    /**
     * Checks the message code and the message type, with the emoji of every type.
     * @param toast the toast under test
     */
    private function runMessageTests(toast:Toast):void
    {
      toast.setMessageCode("Kiss Code Systems");
      assertEquals("getMessageCode after setMessageCode", "Kiss Code Systems", toast.getMessageCode());
      assertEquals("the text label displays the message code", "Kiss Code Systems", getTextLabel(toast).getLabel());
      assertTrue("a toast with a text has a width", toast.getDw() > getTextLabel(toast).getDw());
      assertTrue("a toast with a text has a height", toast.getDh() > getTextLabel(toast).getDh());
      toast.setMessageCode(null);
      assertEquals("getMessageCode after setMessageCode(null)", "", toast.getMessageCode());
      toast.setMessageCode(EnumToastTypes.TOAST_WARNING());
      assertEquals("getMessageCode of a text key", EnumToastTypes.TOAST_WARNING(), toast.getMessageCode());
      toast.setMessageType(EnumToastTypes.TOAST_WARNING());
      assertEquals("getMessageType after setMessageType(warning)", EnumToastTypes.TOAST_WARNING(), toast.getMessageType());
      assertEquals("the emoji of a warning", EnumEmojis.warning_warning(), getTextLabel(toast).getEmojiType());
      toast.setMessageType(EnumToastTypes.TOAST_ERROR());
      assertEquals("getMessageType after setMessageType(error)", EnumToastTypes.TOAST_ERROR(), toast.getMessageType());
      assertEquals("the emoji of an error", EnumEmojis.warning_no_entry(), getTextLabel(toast).getEmojiType());
      toast.setMessageType("nothing");
      assertEquals("getMessageType after the refused setMessageType", EnumToastTypes.TOAST_ERROR(), toast.getMessageType());
      toast.setMessageType(EnumToastTypes.TOAST_INFO());
      assertEquals("getMessageType after setMessageType(info)", EnumToastTypes.TOAST_INFO(), toast.getMessageType());
      assertEquals("the emoji of an information", EnumEmojis.symbols_information_source(), getTextLabel(toast).getEmojiType());
    }
    /**
     * Checks the close timeout: a zero one brings the close button and the mouse, any
     * other one takes them away again. The timeouts set here are long ones: the closing by
     * time can not happen inside the frame of this suite.
     * @param toast the toast under test
     */
    private function runCloseTimeoutTests(toast:Toast):void
    {
      toast.setCloseTimeout(60000);
      assertEquals("getCloseTimeout after setCloseTimeout(60000)", 60000, toast.getCloseTimeout());
      assertFalse("a toast closing by time has no close button", toast.hasCloseButton());
      assertNull("a toast closing by time holds no button", findElementOfClass(toast, ButtonLink));
      assertFalse("a toast closing by time takes no mouse event", toast.mouseEnabled);
      assertFalse("the elements of a toast closing by time take no mouse event", toast.mouseChildren);
      const dwWithoutButton:int = toast.getDw();
      toast.setCloseTimeout(0);
      assertEquals("getCloseTimeout after setCloseTimeout(0)", 0, toast.getCloseTimeout());
      assertTrue("a toast of a zero timeout has a close button", toast.hasCloseButton());
      const buttonLink:ButtonLink = findElementOfClass(toast, ButtonLink) as ButtonLink;
      assertNotNull("a toast of a zero timeout holds a button", buttonLink);
      assertTrue("a toast of a zero timeout takes the mouse", toast.mouseEnabled);
      assertTrue("the elements of a toast of a zero timeout take the mouse", toast.mouseChildren);
      assertTrue("the close button makes the toast wider", toast.getDw() > dwWithoutButton);
      assertTrue("the close button stands at the right of the text"
        , buttonLink.getCx() >= getTextLabel(toast).getCx(true));
      toast.setCloseTimeout(-1);
      assertEquals("getCloseTimeout after the refused setCloseTimeout", 0, toast.getCloseTimeout());
      toast.setCloseTimeout(60000);
      assertFalse("the close button is taken away by a timeout", toast.hasCloseButton());
      assertEquals("the toast takes its width back without the button", dwWithoutButton, toast.getDw());
    }
    /**
     * Checks the maximum width: a long text is broken into several lines inside it, and a
     * zero width lets that text take the room it needs again.
     * @param toast the toast under test
     */
    private function runMaxWidthTests(toast:Toast):void
    {
      toast.setMessageCode("Kiss Code Systems Kiss Code Systems Kiss Code Systems Kiss Code Systems");
      const dwOneLine:int = toast.getDw();
      const dhOneLine:int = toast.getDh();
      toast.setMaxWidth(200);
      assertEquals("getMaxWidth after setMaxWidth", 200, toast.getMaxWidth());
      assertTrue("a toast is not wider than its maximum width", toast.getDw() <= 200);
      assertTrue("a long text is broken into several lines", toast.getDh() > dhOneLine);
      toast.setMaxWidth(-1);
      assertEquals("getMaxWidth after the refused setMaxWidth", 200, toast.getMaxWidth());
      toast.setMaxWidth(0);
      assertEquals("the width of the one line text is taken back", dwOneLine, toast.getDw());
      assertEquals("the height of the one line text is taken back", dhOneLine, toast.getDh());
      toast.setMaxWidth(5000);
      assertEquals("a short text is not stretched to a wide maximum width", dwOneLine, toast.getDw());
      // the dimensions of a toast can not be set from the outside
      const dwBefore:int = toast.getDw();
      const dhBefore:int = toast.getDh();
      toast.setDw(10);
      assertEquals("getDw is not changed by setDw", dwBefore, toast.getDw());
      toast.setDh(10);
      assertEquals("getDh is not changed by setDh", dhBefore, toast.getDh());
      toast.setDwh(10, 10);
      assertEquals("getDw is not changed by setDwh", dwBefore, toast.getDw());
      assertEquals("getDh is not changed by setDwh", dhBefore, toast.getDh());
    }
    /**
     * Checks the closing by the close button: the closed event is dispatched once only,
     * and a closed toast takes no new close timeout.
     * @param toast the toast under test
     */
    private function runClosingTests(toast:Toast):void
    {
      closedCount = 0;
      toast.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CLOSED(), toastClosed);
      toast.setCloseTimeout(0);
      const buttonLink:ButtonLink = findElementOfClass(toast, ButtonLink) as ButtonLink;
      buttonLink.getBaseEventDispatcher().dispatchEvent(new Event(EnumEvents.EVENT_CLICK()));
      assertTrue("the close button closes the toast", toast.getClosed());
      assertEquals("the closed event is dispatched by the close button", 1, closedCount);
      toast.close();
      assertEquals("a closed toast is not closed again", 1, closedCount);
      toast.setCloseTimeout(60000);
      assertEquals("a closed toast takes a new close timeout", 60000, toast.getCloseTimeout());
      assertFalse("a new close timeout opens a closed toast again", toast.getClosed());
      toast.close();
      assertEquals("an opened toast is closed again", 2, closedCount);
      assertEquals("the dispatcher tells the toast as its source", toast, toast.getBaseEventDispatcher().getParentObject());
    }
    /**
     * Returns the text label of the given toast: it is the first label of it, the one of
     * the close button stands after it.
     * @param toast the toast the label is asked of
     */
    private function getTextLabel(toast:Toast):TextLabel
    {
      return findElementOfClass(toast, TextLabel) as TextLabel;
    }
    /**
     * Counts the closed events of the toast under test.
     * @param e the closed event
     */
    private function toastClosed(e:Event):void
    {
      closedCount++;
    }
  }
}
