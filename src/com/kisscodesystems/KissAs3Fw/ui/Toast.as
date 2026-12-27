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
 * Toast.
 * One short message telling the one using the application about something that has
 * happened, a text on a dark rounded rectangle. The ToastManager builds one new object of
 * this class for every message and puts it over everything of the application.
 *
 * MAIN FEATURES:
 * - it displays a message code: a text key follows the language in use, any other text
 *   is displayed as it is
 * - the type of the message decides the emoji standing in front of that text, see the
 *   EnumToastTypes
 * - a message with a close timeout closes itself once that many milliseconds are over,
 *   and it takes no mouse event at all, so the objects under it keep hearing the mouse
 * - a message with a close timeout of zero stays until the close button standing at its
 *   right is pressed, and only such a message has that button
 * - closing does not take this object away: it dispatches the closed event, and the owner
 *   of this object frees it up
 * - the dimensions come from the text, the button and the padding of the application, and
 *   a text wider than the maximum width given is broken into several lines
 */
package com.kisscodesystems.KissAs3Fw.ui
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.base.BaseShape;
  import com.kisscodesystems.KissAs3Fw.base.BaseSprite;
  import com.kisscodesystems.KissAs3Fw.enum.EnumBaseShapeTypes;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumIcons;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextTypes;
  import com.kisscodesystems.KissAs3Fw.enum.EnumToastTypes;
  import flash.events.Event;
  import flash.events.TimerEvent;
  import flash.utils.Timer;
  public class Toast extends BaseSprite
  {
    private var backgroundBaseShape:BaseShape = null;
    private var textLabel:TextLabel = null;
    // the close button, there is one only while the close timeout is zero
    private var closeButtonLink:ButtonLink = null;
    // the timer closing this message, there is one only while the close timeout is not zero
    private var closeTimer:Timer = null;
    private var eventClosed:Event = null;
    private var messageCode:String = "";
    private var messageType:String = EnumToastTypes.TOAST_INFO();
    private var closeTimeout:int = 0;
    // the widest this message can be, a zero one lets the text take the room it needs
    private var maxWidth:int = 0;
    // whether this message has been closed already: it is closed once only, until a new
    // close timeout opens it again
    private var closed:Boolean = false;
    // The re-entrancy latch of the positioning: the text label is measured inside it, and
    // that measuring dispatches the dimensions changed event the positioning listens to.
    private var inRelayout:Boolean = false;
    /**
     * Constructs the Toast object: creates the background and the text label of it with
     * the emoji of an information, then starts to follow the appearance of the
     * application. It has no close button and no close timer until the close timeout is
     * set.
     * @param applicationRef the main application reference
     */
    public function Toast(applicationRef:Application):void
    {
      super(applicationRef);
      if (application.isTraced(1)) application.trace("<" + this + " Toast> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast> applicationRef: " + applicationRef, 0);
      // the owner finds this object by the dispatcher of it when the closed event arrives
      setEventDispatcherObjectToThis();
      eventClosed = new Event(EnumEvents.EVENT_CLOSED());
      backgroundBaseShape = new BaseShape(application);
      addChild(backgroundBaseShape);
      backgroundBaseShape.setIsBright(false);
      backgroundBaseShape.setType(EnumBaseShapeTypes.BASE_SHAPE_TYPE_NOT_PRESSED());
      textLabel = new TextLabel(application);
      textLabel.setPaddingEnabled(false);
      addChild(textLabel);
      textLabel.setType(EnumTextTypes.TEXT_TYPE_MID());
      textLabel.setEmoji(EnumToastTypes.emojiOfType(messageType));
      textLabel.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), elementResized);
      setMouseFollowing();
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_PADDING_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_RADIUS_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_DARK_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_MID_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_BRIGHT_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_ALPHA_CHANGED(), appearanceChanged);
      relayout();
      if (application.isTraced(1)) application.trace("<" + this + " Toast> constructed.", 1);
    }
    /**
     * Returns the message code this toast displays: a text key or a plain text.
     */
    public function getMessageCode():String
    {
      return messageCode;
    }
    /**
     * Sets the message code this toast displays. A text key is displayed in the current
     * language of the application and follows every change of it, every other text is
     * displayed as it is.
     * @param newMessageCode the text key or the text of the message
     */
    public function setMessageCode(newMessageCode:String):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setMessageCode> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setMessageCode> newMessageCode: " + newMessageCode, 0);
      messageCode = newMessageCode == null ? "" : newMessageCode;
      textLabel.setLabel(messageCode);
      relayout();
    }
    /**
     * Returns the type of this toast, an EnumToastTypes value.
     */
    public function getMessageType():String
    {
      return messageType;
    }
    /**
     * Sets the type of this toast and draws the emoji of that type in front of the text.
     * Anything that is not a type of a toast is refused.
     * @param newMessageType the new type, an EnumToastTypes value
     */
    public function setMessageType(newMessageType:String):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setMessageType> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setMessageType> newMessageType: " + newMessageType, 0);
      if (!EnumToastTypes.isToastType(newMessageType))
      {
        if (application.isTraced(6)) application.trace("<" + this + " Toast setMessageType> this is not a type of a toast!", 6);
        return;
      }
      messageType = newMessageType;
      textLabel.setEmoji(EnumToastTypes.emojiOfType(messageType));
      relayout();
    }
    /**
     * Returns the close timeout of this toast in milliseconds, zero when it stays until
     * the close button is pressed.
     */
    public function getCloseTimeout():int
    {
      return closeTimeout;
    }
    /**
     * Sets the close timeout of this toast and starts that time from the beginning. A
     * timeout of zero means no closing by time at all: this toast gets the close button
     * then, and it stays until that one is pressed. A negative timeout is refused. A
     * closed toast that is still kept by its owner is opened again by a new timeout, so it
     * can be closed once more.
     * @param newCloseTimeout the milliseconds this toast is displayed for, or zero
     */
    public function setCloseTimeout(newCloseTimeout:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setCloseTimeout> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setCloseTimeout> newCloseTimeout: " + newCloseTimeout, 0);
      if (newCloseTimeout < 0)
      {
        if (application.isTraced(6)) application.trace("<" + this + " Toast setCloseTimeout> the timeout is negative!", 6);
        return;
      }
      closed = false;
      closeTimeout = newCloseTimeout;
      dropCloseTimer();
      if (closeTimeout == 0)
      {
        createCloseButton();
      }
      else
      {
        destroyCloseButton();
        createCloseTimer();
      }
      setMouseFollowing();
      relayout();
    }
    /**
     * Tells whether this toast has the close button: only the one staying until it is
     * closed by hand has it.
     */
    public function hasCloseButton():Boolean
    {
      return closeButtonLink != null;
    }
    /**
     * Returns the widest this toast can be, zero when there is no limit at all.
     */
    public function getMaxWidth():int
    {
      return maxWidth;
    }
    /**
     * Sets the widest this toast can be: a text that does not fit into that width is
     * broken into several lines. A zero width lets the text take the room it needs.
     * @param newMaxWidth the maximum width of this toast
     */
    public function setMaxWidth(newMaxWidth:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setMaxWidth> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setMaxWidth> newMaxWidth: " + newMaxWidth, 0);
      if (newMaxWidth < 0 || newMaxWidth == maxWidth)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Toast setMaxWidth> nothing to do with it.", 0);
        return;
      }
      maxWidth = newMaxWidth;
      relayout();
    }
    /**
     * Tells whether this toast has been closed already.
     */
    public function getClosed():Boolean
    {
      return closed;
    }
    /**
     * Closes this toast: the closing timer is stopped and the closed event is dispatched,
     * the owner of this toast frees it up on that. A toast is closed once only, until a
     * new close timeout opens it again.
     * The event is the very last thing done here on purpose: the owner destroys this
     * object while that event is being dispatched.
     */
    public function close():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast close> called.", 1);
      if (closed)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Toast close> this toast is closed already.", 0);
        return;
      }
      closed = true;
      dropCloseTimer();
      getBaseEventDispatcher().dispatchEvent(eventClosed);
    }
    /**
     * The width of this toast comes from its text, its button and the padding of the
     * application, so this does nothing.
     * @param newdw the new width
     */
    override public function setDw(newdw:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setDw> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setDw> newdw: " + newdw, 0);
      if (application.isTraced(1)) application.trace("<" + this + " Toast setDw> do nothing.", 1);
    }
    /**
     * The height of this toast comes from its text, its button and the padding of the
     * application, so this does nothing.
     * @param newdh the new height
     */
    override public function setDh(newdh:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setDh> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setDh> newdh: " + newdh, 0);
      if (application.isTraced(1)) application.trace("<" + this + " Toast setDh> do nothing.", 1);
    }
    /**
     * The dimensions of this toast come from its text, its button and the padding of the
     * application, so this does nothing.
     * @param newdw the new width
     * @param newdh the new height
     */
    override public function setDwh(newdw:int, newdh:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setDwh> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setDwh> newdw: " + newdw, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Toast setDwh> newdh: " + newdh, 0);
      if (application.isTraced(1)) application.trace("<" + this + " Toast setDwh> do nothing.", 1);
    }
    /**
     * Renders this toast in its initialized state as soon as it gets onto the stage.
     * @param e the added to stage event
     */
    override protected function addedToStage(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast addedToStage> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast addedToStage> e: " + e, 0);
      super.addedToStage(e);
      relayout();
    }
    /**
     * This toast registers nothing on the stage, so there is nothing to be dropped here.
     * @param e the removed from stage event
     */
    override protected function removedFromStage(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast removedFromStage> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast removedFromStage> e: " + e, 0);
      super.removedFromStage(e);
    }
    /**
     * Builds the close button at the right of the text, when there is none yet.
     */
    private function createCloseButton():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast createCloseButton> called.", 1);
      if (closeButtonLink != null)
      {
        return;
      }
      closeButtonLink = new ButtonLink(application);
      addChild(closeButtonLink);
      closeButtonLink.setIcon(EnumIcons.close());
      closeButtonLink.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CLICK(), closeButtonLinkClick);
      closeButtonLink.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), elementResized);
    }
    /**
     * Frees up the close button, when there is one. The listeners of it stand on its own
     * dispatcher, so the destroy of it drops them as well.
     */
    private function destroyCloseButton():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast destroyCloseButton> called.", 1);
      if (closeButtonLink != null)
      {
        closeButtonLink.destroy();
        if (contains(closeButtonLink))
        {
          removeChild(closeButtonLink);
        }
        closeButtonLink = null;
      }
    }
    /**
     * Starts the timer closing this toast once the close timeout is over.
     */
    private function createCloseTimer():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast createCloseTimer> called.", 1);
      closeTimer = new Timer(closeTimeout, 1);
      closeTimer.addEventListener(TimerEvent.TIMER_COMPLETE, closeTimerComplete);
      closeTimer.start();
    }
    /**
     * Stops and frees up the timer closing this toast, when there is one.
     */
    private function dropCloseTimer():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast dropCloseTimer> called.", 1);
      if (closeTimer != null)
      {
        closeTimer.stop();
        closeTimer.removeEventListener(TimerEvent.TIMER_COMPLETE, closeTimerComplete);
        closeTimer = null;
      }
    }
    /**
     * Lets the mouse reach this toast only while it has the close button: a toast closing
     * itself by time takes no mouse event at all, so it never covers the objects under it.
     */
    private function setMouseFollowing():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast setMouseFollowing> called.", 1);
      mouseEnabled = closeButtonLink != null;
      mouseChildren = closeButtonLink != null;
    }
    /**
     * Positions the text and the close button next to each other, takes the dimensions of
     * this toast and draws the background again. The text takes the room it needs first,
     * and it is broken into several lines only when that is wider than the room the
     * maximum width of this toast leaves for it.
     */
    private function relayout():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast relayout> called.", 1);
      if (inRelayout)
      {
        return;
      }
      inRelayout = true;
      const padding:int = application.getDynamicsConfig().getAppPadding();
      const buttonDw:int = closeButtonLink == null ? 0 : closeButtonLink.getDw();
      const buttonDh:int = closeButtonLink == null ? 0 : closeButtonLink.getDh();
      const buttonRoom:int = closeButtonLink == null ? 0 : buttonDw + padding;
      const labelRoom:int = maxWidth - 2 * padding - buttonRoom;
      textLabel.setMaxWidth(0, false);
      if (maxWidth > 0 && labelRoom > 0 && textLabel.getDw() > labelRoom)
      {
        textLabel.setMaxWidth(labelRoom, true);
      }
      const contentDh:int = Math.max(textLabel.getDh(), buttonDh);
      textLabel.setCxy(padding, padding + (contentDh - textLabel.getDh()) / 2);
      if (closeButtonLink != null)
      {
        closeButtonLink.setCxy(textLabel.getCx(true) + padding, padding + (contentDh - buttonDh) / 2);
      }
      super.setDwh(textLabel.getDw() + buttonRoom + 2 * padding, contentDh + 2 * padding);
      redrawBackground();
      inRelayout = false;
    }
    /**
     * Draws the background of this toast in its current size, with the colors and the
     * radius of the application.
     */
    private function redrawBackground():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast redrawBackground> called.", 1);
      backgroundBaseShape.setColorsAndAlpha(application.getDynamicsConfig().getAppBackgroundColorDark()
        , application.getDynamicsConfig().getAppBackgroundColorDark()
        , application.getDynamicsConfig().getAppBackgroundColorMid()
        , application.getDynamicsConfig().getAppBackgroundColorAlpha()
        , application.getDynamicsConfig().getAppBackgroundColorBright());
      backgroundBaseShape.setRadius(application.getDynamicsConfig().getAppRadius());
      backgroundBaseShape.setDwh(getDw(), getDh());
      backgroundBaseShape.drawRect();
    }
    /**
     * Positions everything again after the text or the close button has taken a new size:
     * a change of the language or of the font size does that.
     * @param e the dimensions changed event of the text label or of the close button
     */
    private function elementResized(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast elementResized> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast elementResized> e: " + e, 0);
      relayout();
    }
    /**
     * Positions and draws everything again after the padding, the radius or a background
     * color of the application has been changed.
     * @param e the changed event of the application
     */
    private function appearanceChanged(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast appearanceChanged> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast appearanceChanged> e: " + e, 0);
      relayout();
    }
    /**
     * Closes this toast when its close button has been pressed.
     * @param e the click event of the close button
     */
    private function closeButtonLinkClick(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast closeButtonLinkClick> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast closeButtonLinkClick> e: " + e, 0);
      close();
    }
    /**
     * Closes this toast when its close timeout is over.
     * @param e the timer complete event
     */
    private function closeTimerComplete(e:TimerEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast closeTimerComplete> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast closeTimerComplete> e: " + e, 0);
      close();
    }
    /**
     * Destroys this object and frees up everything.
     */
    override public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Toast destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Toast destroy> 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher().", 0);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_PADDING_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_RADIUS_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_DARK_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_MID_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_BRIGHT_CHANGED(), appearanceChanged);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_BACKGROUND_COLOR_ALPHA_CHANGED(), appearanceChanged);
      dropCloseTimer();
      if (application.isTraced(0)) application.trace("<" + this + " Toast destroy> 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.", 0);
      eventClosed.stopImmediatePropagation();
      if (application.isTraced(0)) application.trace("<" + this + " Toast destroy> 3: calling the super destroy.", 0);
      // the step 4 is logged before the super destroy on purpose: that one clears the
      // application reference of this object, so nothing can be traced after it
      if (application.isTraced(0)) application.trace("<" + this + " Toast destroy> 4: every reference and value should be reset to null, 0 or false.", 0);
      super.destroy();
      backgroundBaseShape = null;
      textLabel = null;
      closeButtonLink = null;
      eventClosed = null;
      messageCode = null;
      messageType = null;
      closeTimeout = 0;
      maxWidth = 0;
      closed = false;
      inRelayout = false;
    }
  }
}
