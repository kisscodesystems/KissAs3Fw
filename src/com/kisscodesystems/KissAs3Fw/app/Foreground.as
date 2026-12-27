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
 * Foreground.
 * The top layer of the application: it displays the alerts and the lists that
 * have to be answered before anything else can be done.
 *
 * MAIN FEATURES:
 * - displays alerts with an ok, or with an ok and a cancel button
 * - displays the list of the widgets and the list of the widget containers
 * - a newer alert goes to the bottom of the contents, as a multiple content works
 * - an alert without an ok button carries no answer at all: it stays until a closeAlert
 *   of the unique string of it, which is how a long work is told about
 * - invisible by default, and it becomes invisible again when nothing is left on it
 * - an alert is only as tall as its message and its buttons need: a short message is not
 *   left standing far above its buttons, and a long one is scrolled inside its text box
 *   once the alert has reached the half of the height of the application
 * - the holder takes the size of the content it displays, so every content keeps the
 *   size it has been built for while another one is being displayed
 */
package com.kisscodesystems.KissAs3Fw.app
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.base.BaseScroll;
  import com.kisscodesystems.KissAs3Fw.base.BaseSprite;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumIcons;
  import com.kisscodesystems.KissAs3Fw.enum.EnumOkCancel;
  import com.kisscodesystems.KissAs3Fw.enum.EnumSounds;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextKeys;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextTypes;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonText;
  import com.kisscodesystems.KissAs3Fw.ui.ContentMultiple;
  import com.kisscodesystems.KissAs3Fw.ui.ContentSingle;
  import com.kisscodesystems.KissAs3Fw.ui.ListPanel;
  import com.kisscodesystems.KissAs3Fw.ui.ListPicker;
  import com.kisscodesystems.KissAs3Fw.ui.TextBox;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import com.kisscodesystems.KissAs3Fw.ui.Widget;
  import flash.events.Event;
  import flash.events.MouseEvent;
  import flash.geom.Point;
  public class Foreground extends BaseSprite
  {
    // the holder of everything this object displays
    protected var contentMultiple:ContentMultiple = null;
    // the size every content of the holder has been built for, the width in the x and the
    // height in the y of a point, stored by the very same index the content has
    private var contentSizesArray:Array = null;
    // the elements of the list of the widgets, and the index of the content holding them
    private var widgetsLabel:TextLabel = null;
    private var widgetsList:ListPanel = null;
    private var widgetListIndex:int = -1;
    // the elements of the list of the widget containers to move a widget into,
    // the index of the content holding them and the widget to be moved
    private var contentsLabel:TextLabel = null;
    private var contentsListPicker:ListPicker = null;
    private var widgetMoveIndex:int = -1;
    private var widgetToBeMoved:Widget = null;
    /**
     * Constructs the foreground. It holds nothing and it is invisible until the
     * first alert or list is asked for.
     * @param applicationRef the main application reference
     */
    public function Foreground(applicationRef:Application):void
    {
      super(applicationRef);
      if (application.isTraced(1)) application.trace("<" + this + " Foreground> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground> applicationRef: " + applicationRef, 0);
      visible = false;
      if (application.isTraced(1)) application.trace("<" + this + " Foreground> constructed.", 1);
    }
    /**
     * Creates a new alert with an ok, and optionally with a cancel button on it.
     * An alert asked for without an ok button carries no answer at all: the message of it
     * fills the whole content and nothing but a closeAlert of the unique string of it takes
     * it away. That is the way a long work is told about, see the runWithLoading of the
     * application: there is nothing to be answered while that work is being done, and no
     * sound is played for it either, the message disappears by itself when it is over.
     * A cancel button alone is not possible: an alert asked for with a cancel and without
     * an ok is the message alone, just like any other one without an ok.
     * @param messageString the message to be displayed
     * @param uniqueString the unique identifier of this alert, the custom event
     *                     strings of the buttons are built of it, and the closeAlert
     *                     of this very string is the one closing this alert
     * @param eventOK whether the ok button is needed
     * @param eventCANCEL whether the cancel button is needed as well
     * @param prio whether this alert has to be the active content right away
     * @param fullscreen whether this alert has to fill the whole application
     */
    public function createAlert(messageString:String
        , uniqueString:String
        , eventOK:Boolean
        , eventCANCEL:Boolean
        , prio:Boolean = false
        , fullscreen:Boolean = false):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground createAlert> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> messageString: " + messageString, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> uniqueString: " + uniqueString, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> eventOK: " + eventOK, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> eventCANCEL: " + eventCANCEL, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> prio: " + prio, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> fullscreen: " + fullscreen, 0);
      if (messageString == null)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlert> an alert without a message displays nothing.", 0);
        return;
      }
      createContentMultiple(fullscreen);
      const index:int = contentMultiple.addContent(uniqueString);
      if (index < 0)
      {
        if (application.isTraced(6)) application.trace("<" + this + " Foreground createAlert> unable to add the content of this alert.", 6);
        // the holder has been given its biggest size above, the displayed content takes it back
        fitContentMultiple();
        return;
      }
      prepareContent(index);
      const margin:int = application.getDynamicsConfig().getAppMargin();
      const textBox:TextBox = new TextBox(application);
      contentMultiple.addToContent(index, textBox, 0);
      textBox.setCxy(margin, margin);
      // the wrapping and the width come before the message: a wrapped text is measured by
      // the width of its box
      textBox.setWordWrap(true);
      textBox.setDw(contentMultiple.getDw() - 2 * margin);
      textBox.setLabel(messageString);
      const buttonOK:ButtonText = eventOK
          ? createAlertButton(index, uniqueString, EnumOkCancel.OC_OK(), EnumIcons.ok()) : null;
      // the room the holder has got at most, without the buttons standing under the message
      const maxTextDh:int = contentMultiple.getDh() - 2 * margin - (buttonOK != null ? buttonOK.getDh() + margin : 0);
      // a fullscreen alert fills the whole application, any other one is only as tall as its
      // message, and a message longer than that room is scrolled inside its own text box
      textBox.setDh(fullscreen ? maxTextDh : Math.min(textBox.getTextDh(), maxTextDh));
      if (buttonOK != null)
      {
        if (eventCANCEL)
        {
          const buttonCANCEL:ButtonText = createAlertButton(index, uniqueString, EnumOkCancel.OC_CANCEL(), EnumIcons.cancel());
          buttonOK.setCxy((contentMultiple.getDw() - buttonOK.getDw() - buttonCANCEL.getDw() - margin) / 2
              , textBox.getCy(true) + margin);
          buttonCANCEL.setCxy(buttonOK.getCx(true) + margin, buttonOK.getCy());
          application.getSoundManager().playSound(EnumSounds.confirm());
        }
        else
        {
          buttonOK.setCxy((contentMultiple.getDw() - buttonOK.getDw()) / 2, textBox.getCy(true) + margin);
          application.getSoundManager().playSound(EnumSounds.message());
        }
      }
      // the alert ends one margin under its lowest element: the buttons if there are any,
      // the message otherwise
      const alertDh:int = (buttonOK != null ? buttonOK.getCy(true) : textBox.getCy(true)) + margin;
      registerContentSize(index, contentMultiple.getDw(), alertDh);
      setActiveIndex(prio ? index : 0);
    }
    /**
     * Closes the alert belonging to the unique string given when it has been created.
     * The elements of it are not removed one by one: there is no reference to them
     * anymore, so the content itself frees them up.
     * @param uniqueString the unique identifier of the alert to be closed
     */
    public function closeAlert(uniqueString:String):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground closeAlert> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground closeAlert> uniqueString: " + uniqueString, 0);
      if (contentMultiple == null)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Foreground closeAlert> there is no alert to be closed.", 0);
        return;
      }
      const index:int = contentMultiple.getContentIndexByLabel(uniqueString);
      if (index != -1)
      {
        removeContent(index);
      }
      setVisibleFalseIfNoMoreObjects();
    }
    /**
     * Creates the list of the widgets of this application. Picking one of them
     * takes the one using the application to that widget.
     */
    public function createWidgetsList():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground createWidgetsList> called.", 1);
      if (application.getMiddleground() == null)
      {
        if (application.isTraced(6)) application.trace("<" + this + " Foreground createWidgetsList> there is no middleground to ask the widgets from.", 6);
        return;
      }
      createContentMultiple();
      if (widgetListIndex != -1)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Foreground createWidgetsList> the list of the widgets is already displayed.", 0);
        fitContentMultiple();
        return;
      }
      const margin:int = application.getDynamicsConfig().getAppMargin();
      widgetListIndex = contentMultiple.addContent(EnumTextKeys.LISTS_OF_THE_WIDGETS());
      prepareContent(widgetListIndex);
      // a list is built to the whole room of the holder, the number of its rows is counted from that
      registerContentSize(widgetListIndex, contentMultiple.getDw(), contentMultiple.getDh());
      widgetsLabel = new TextLabel(application);
      contentMultiple.addToContent(widgetListIndex, widgetsLabel, 0);
      widgetsLabel.setType(EnumTextTypes.TEXT_TYPE_DARK());
      widgetsLabel.setLabel(EnumTextKeys.LISTS_OF_THE_WIDGETS());
      widgetsLabel.setCxy(margin, margin);
      widgetsList = new ListPanel(application);
      // the row of the cell 1 is left empty on purpose: it keeps this list one margin away
      // from the label above it
      contentMultiple.addToContent(widgetListIndex, widgetsList, 2);
      widgetsList.setDw(contentMultiple.getDw() - 2 * margin);
      widgetsList.setCxy(widgetsLabel.getCx(), widgetsLabel.getCy(true) + margin);
      widgetsList.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), goToTheWidget);
      widgetsList.setMultiple(false);
      widgetsList.setArrays(application.getMiddleground().getWidgets().getWidgetHeaders()
          , application.getMiddleground().getWidgets().getWidgetIds());
      widgetsList.setNumOfElements(calcNumOfElements(widgetsLabel.getCy(true) + 2 * margin
          + 2 * application.getDynamicsConfig().getAppPadding()
          + application.getComponentsConfig().getScrollMargin(), widgetsList.getTextType()));
      setActiveIndex(0);
      if (stage != null)
      {
        stage.addEventListener(MouseEvent.MOUSE_DOWN, cancelWidgetsList, false, 0, true);
      }
    }
    /**
     * Destroys the list of the widgets.
     */
    public function closeWidgetsList():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground closeWidgetsList> called.", 1);
      if (widgetListIndex != -1)
      {
        if (stage != null)
        {
          stage.removeEventListener(MouseEvent.MOUSE_DOWN, cancelWidgetsList);
        }
        // the elements are removed on demand here, outside of the destroy of this
        // object, so every one of them has to be freed up by hand
        contentMultiple.removeFromContent(widgetListIndex, widgetsLabel);
        widgetsLabel.destroy();
        widgetsLabel = null;
        contentMultiple.removeFromContent(widgetListIndex, widgetsList);
        widgetsList.destroy();
        widgetsList = null;
        removeContent(widgetListIndex);
        widgetListIndex = -1;
      }
      setVisibleFalseIfNoMoreObjects();
    }
    /**
     * Creates the list of the widget containers the given widget can be moved into.
     * @param widget the widget to be moved into another container
     */
    public function createContentsList(widget:Widget):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground createContentsList> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createContentsList> widget: " + widget, 0);
      if (application.getMiddleground() == null || widget == null)
      {
        if (application.isTraced(6)) application.trace("<" + this + " Foreground createContentsList> there is no middleground or no widget to work with.", 6);
        return;
      }
      createContentMultiple();
      if (widgetMoveIndex != -1)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Foreground createContentsList> the list of the contents is already displayed.", 0);
        fitContentMultiple();
        return;
      }
      const margin:int = application.getDynamicsConfig().getAppMargin();
      widgetToBeMoved = widget;
      widgetMoveIndex = contentMultiple.addContent(EnumTextKeys.LISTS_OF_THE_CONTENTS_TO_MOVE_INTO());
      prepareContent(widgetMoveIndex);
      // the picker opens its list downwards, so it keeps the whole room of the holder for that
      registerContentSize(widgetMoveIndex, contentMultiple.getDw(), contentMultiple.getDh());
      contentsLabel = new TextLabel(application);
      contentMultiple.addToContent(widgetMoveIndex, contentsLabel, 0);
      contentsLabel.setType(EnumTextTypes.TEXT_TYPE_DARK());
      contentsLabel.setLabel(EnumTextKeys.LISTS_OF_THE_CONTENTS_TO_MOVE_INTO());
      contentsLabel.setCxy(margin, margin);
      contentsListPicker = new ListPicker(application);
      // the row of the cell 1 is left empty on purpose: it keeps this picker one margin
      // away from the label above it
      contentMultiple.addToContent(widgetMoveIndex, contentsListPicker, 2);
      contentsListPicker.setDw(contentsLabel.getDw());
      const array:Array = new Array();
      for (var i:int = 0; i < application.getMiddleground().getWidgets().getNumOfContents(); i++)
      {
        array.push(i + 1);
      }
      contentsListPicker.setArrays(array, array);
      contentsListPicker.setNumOfElements(calcNumOfElements(contentsLabel.getCy(true) + 2 * margin
          + 2 * application.getDynamicsConfig().getAppPadding()
          + application.getComponentsConfig().getScrollMargin(), contentsListPicker.getTextType()));
      contentsListPicker.setSelectedIndex(widget.getContentId());
      contentsListPicker.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), moveToTheContent);
      setActiveIndex(0);
      if (stage != null)
      {
        stage.addEventListener(MouseEvent.MOUSE_DOWN, cancelMoveListPicker, false, 0, true);
      }
    }
    /**
     * Destroys the list of the widget containers.
     */
    public function closeContentsList():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground closeContentsList> called.", 1);
      if (widgetMoveIndex != -1)
      {
        if (stage != null)
        {
          stage.removeEventListener(MouseEvent.MOUSE_DOWN, cancelMoveListPicker);
        }
        // the elements are removed on demand here, outside of the destroy of this
        // object, so every one of them has to be freed up by hand
        contentMultiple.removeFromContent(widgetMoveIndex, contentsLabel);
        contentsLabel.destroy();
        contentsLabel = null;
        contentMultiple.removeFromContent(widgetMoveIndex, contentsListPicker);
        contentsListPicker.destroy();
        contentsListPicker = null;
        removeContent(widgetMoveIndex);
        widgetMoveIndex = -1;
        widgetToBeMoved = null;
      }
      setVisibleFalseIfNoMoreObjects();
    }
    /**
     * Repaints and repositions everything after the dimensions of this object have
     * been changed.
     */
    override protected function doDimensionsChanged():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground doDimensionsChanged> called.", 1);
      foregroundRedraw();
      reposContentMultiple();
      super.doDimensionsChanged();
    }
    /**
     * Creates the holder of the displayed objects if there is none of it yet, and gives it
     * the biggest size a new content can be built to. The holder takes the size of the
     * content it displays as soon as the new one has been built, see the setActiveIndex.
     * @param fullscreen whether the holder has to fill the whole application
     */
    protected function createContentMultiple(fullscreen:Boolean = false):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground createContentMultiple> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createContentMultiple> fullscreen: " + fullscreen, 0);
      if (contentMultiple == null)
      {
        setVisible(true);
        contentMultiple = new ContentMultiple(application);
        addChild(contentMultiple);
        contentMultiple.setButtonBarVisible(false);
        contentSizesArray = new Array();
      }
      if (fullscreen)
      {
        contentMultiple.setDwh(getDw(), getDh());
      }
      else
      {
        contentMultiple.setDwh(getDw() * (application.getDynamicsConfig().weAreInDesktopMode() ? 1 / 2 : 4 / 5), getDh() * 1 / 2);
      }
      reposContentMultiple();
    }
    /**
     * Displays the content of the given index, and the holder takes the size that content
     * has been built for.
     * @param index the index of the content to be displayed
     */
    protected function setActiveIndex(index:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground setActiveIndex> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground setActiveIndex> index: " + index, 0);
      if (contentMultiple != null)
      {
        contentMultiple.setActiveIndex(index);
        fitContentMultiple();
      }
    }
    /**
     * Frees up the holder of the displayed objects and hides this object when there
     * is nothing left to be displayed.
     */
    protected function setVisibleFalseIfNoMoreObjects():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground setVisibleFalseIfNoMoreObjects> called.", 1);
      if (contentMultiple != null && contentMultiple.getNumOfContents() == 0)
      {
        // the holder is removed on demand here, outside of the destroy of this
        // object, so it has to be freed up by hand
        contentMultiple.destroy();
        if (contains(contentMultiple))
        {
          removeChild(contentMultiple);
        }
        contentMultiple = null;
        contentSizesArray.splice(0);
        contentSizesArray = null;
        setVisible(false);
      }
    }
    /**
     * Repaints this object in its current size. It is a fully transparent rectangle:
     * it catches every click that would otherwise reach the layers below it.
     */
    protected function foregroundRedraw():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground foregroundRedraw> called.", 1);
      graphics.clear();
      graphics.lineStyle(0, 0, 0);
      graphics.beginFill(0, 0);
      graphics.drawRect(0, 0, getDw(), getDh());
      graphics.endFill();
    }
    /**
     * Prepares a content that has just been built on this layer: the elements of it stand in
     * one single column, it is never scrolled and it has no frame around it.
     * Everything this layer displays is built to the room that content has got: the text of
     * an alert is scrolled inside its own text box and a list is scrolled inside its own
     * frame, so the content holding them has nothing to be scrolled. And it must not be
     * scrolled either: an answer that slides away from under the pointer of the one giving
     * it is the last thing an alert needs.
     * The frame is dropped as well: the elements standing here carry the frames of their
     * own, so a frame around them would only draw a second box around the same question.
     * @param index the index of the content to be prepared
     */
    private function prepareContent(index:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground prepareContent> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground prepareContent> index: " + index, 0);
      contentMultiple.setElementsFix(index, 0);
      const baseScroll:BaseScroll = contentMultiple.getBaseScroll(index);
      if (baseScroll != null)
      {
        baseScroll.setEnabledHorizontal(false);
        baseScroll.setEnabledVertical(false);
        baseScroll.setShapeFrameVisible(false);
      }
      const contentSingle:ContentSingle = contentMultiple.getContentSingle(index);
      if (contentSingle != null)
      {
        contentSingle.enableScrollingFromOthers = false;
      }
    }
    /**
     * Stores the size a content of the holder has been built for. The holder takes this size
     * every time that content becomes the displayed one.
     * @param index the index of that content
     * @param dw the width of that content
     * @param dh the height of that content
     */
    private function registerContentSize(index:int, dw:int, dh:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground registerContentSize> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground registerContentSize> index: " + index, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground registerContentSize> dw: " + dw, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground registerContentSize> dh: " + dh, 0);
      contentSizesArray[index] = new Point(dw, dh);
    }
    /**
     * Removes the content of the given index together with the size stored for it, so the
     * stored sizes keep standing by the very same indexes the contents do, then fits the
     * holder to the content displayed from now on.
     * @param index the index of the content to be removed
     */
    private function removeContent(index:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground removeContent> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground removeContent> index: " + index, 0);
      if (index >= 0 && index < contentMultiple.getNumOfContents())
      {
        contentMultiple.removeContent(index);
        contentSizesArray.splice(index, 1);
        fitContentMultiple();
      }
    }
    /**
     * Resizes the holder to the size the displayed content has been built for, and places it
     * into the middle of this object again. The removing of the displayed content leaves no
     * content displayed at all, and an empty holder would block everything below it, so the
     * first one of the remaining contents is displayed then.
     */
    private function fitContentMultiple():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground fitContentMultiple> called.", 1);
      if (contentMultiple == null || contentMultiple.getNumOfContents() == 0)
      {
        if (application.isTraced(0)) application.trace("<" + this + " Foreground fitContentMultiple> there is no content to be fitted to.", 0);
        return;
      }
      if (contentMultiple.getActiveIndex() == -1)
      {
        contentMultiple.setActiveIndex(0);
      }
      const contentSize:Point = contentSizesArray[contentMultiple.getActiveIndex()] as Point;
      if (contentSize != null)
      {
        contentMultiple.setDwh(contentSize.x, contentSize.y);
      }
      reposContentMultiple();
    }
    /**
     * Creates one answer button of an alert.
     * @param index the index of the content of that alert
     * @param uniqueString the unique identifier of that alert
     * @param answer the ok or the cancel answer of that alert
     * @param iconType the icon to be displayed on the button
     */
    private function createAlertButton(index:int, uniqueString:String, answer:String, iconType:String):ButtonText
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground createAlertButton> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlertButton> index: " + index, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlertButton> uniqueString: " + uniqueString, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlertButton> answer: " + answer, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground createAlertButton> iconType: " + iconType, 0);
      const buttonText:ButtonText = new ButtonText(application);
      contentMultiple.addToContent(index, buttonText, 1);
      buttonText.setLabel(answer);
      // the one waiting for this answer is listening on the dispatcher of the
      // application for exactly this event string
      buttonText.setCustomEventString(uniqueString + answer);
      buttonText.setIcon(iconType);
      return buttonText;
    }
    /**
     * Calculates how many elements of a list fit into the free height of the holder.
     * @param usedHeight the height taken by everything standing above that list
     * @param textType the text type the elements of that list are displayed with
     */
    private function calcNumOfElements(usedHeight:int, textType:String):int
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground calcNumOfElements> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground calcNumOfElements> usedHeight: " + usedHeight, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground calcNumOfElements> textType: " + textType, 0);
      const num:int = Math.max(1, Math.floor((contentMultiple.getDh() - usedHeight)
          / application.getDynamicsConfig().getTextFieldHeight(textType)));
      if (application.isTraced(0)) application.trace("<" + this + " Foreground calcNumOfElements> num: " + num, 0);
      return num;
    }
    /**
     * Tells whether the last click has happened outside of the area of the holder.
     */
    private function clickedElsewhere():Boolean
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground clickedElsewhere> called.", 1);
      const elsewhere:Boolean = !(mouseX > contentMultiple.getCx() && mouseX < contentMultiple.getCx(true)
        && mouseY > contentMultiple.getCy() && mouseY < contentMultiple.getCy(true));
      if (application.isTraced(0)) application.trace("<" + this + " Foreground clickedElsewhere> elsewhere: " + elsewhere, 0);
      return elsewhere;
    }
    /**
     * A widget has been picked from the list, so the application goes to that one.
     * @param e the changed event of the list of the widgets
     */
    private function goToTheWidget(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground goToTheWidget> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground goToTheWidget> e: " + e, 0);
      const targetWidget:Widget = application.getMiddleground().getWidgets().getWidgetByHeader(
          widgetsList.getArrayLabels()[widgetsList.getSelectedIndexes()[0]]);
      application.getMiddleground().getWidgets().goToTheWidget(targetWidget);
      if (application.getComponentsConfig().getPanelSettingsEnabled())
      {
        application.getMiddleground().showWidgetContainer(targetWidget.getContentId());
      }
      closeWidgetsList();
      e.stopImmediatePropagation();
    }
    /**
     * Closes the list of the widgets when the click has happened outside of it.
     * @param e the mouse down event of the stage
     */
    private function cancelWidgetsList(e:MouseEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground cancelWidgetsList> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground cancelWidgetsList> e: " + e, 0);
      if (clickedElsewhere())
      {
        closeWidgetsList();
      }
    }
    /**
     * A widget container has been picked, so the widget moves into that one.
     * @param e the changed event of the list of the widget containers
     */
    private function moveToTheContent(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground moveToTheContent> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground moveToTheContent> e: " + e, 0);
      application.getMiddleground().getWidgets().moveWidgetFromContent(widgetToBeMoved.getContentId()
          , contentsListPicker.getSelectedIndex(), widgetToBeMoved, true);
      closeContentsList();
      e.stopImmediatePropagation();
    }
    /**
     * Closes the list of the widget containers when the click has happened outside of it.
     * @param e the mouse down event of the stage
     */
    private function cancelMoveListPicker(e:MouseEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground cancelMoveListPicker> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground cancelMoveListPicker> e: " + e, 0);
      if (clickedElsewhere())
      {
        closeContentsList();
      }
    }
    /**
     * Positions the holder of the displayed objects into the middle of this object.
     */
    private function reposContentMultiple():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground reposContentMultiple> called.", 1);
      if (contentMultiple != null)
      {
        contentMultiple.setCxy((getDw() - contentMultiple.getDw()) / 2, (getDh() - contentMultiple.getDh()) / 2);
      }
    }
    /**
     * Sets whether this object is visible. The layers below it must not be reachable
     * while it is, so the middleground is hidden together with it.
     * @param b whether this object has to be visible
     */
    private function setVisible(b:Boolean):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground setVisible> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground setVisible> b: " + b, 0);
      visible = b;
      if (application.getMiddleground() != null)
      {
        application.getMiddleground().setVisible(!visible);
      }
    }
    /**
     * Destroys this object and frees up everything.
     */
    override public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Foreground destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Foreground destroy> 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher().", 0);
      if (stage != null)
      {
        stage.removeEventListener(MouseEvent.MOUSE_DOWN, cancelWidgetsList);
        stage.removeEventListener(MouseEvent.MOUSE_DOWN, cancelMoveListPicker);
      }
      if (application.isTraced(0)) application.trace("<" + this + " Foreground destroy> 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.", 0);
      if (contentSizesArray != null)
      {
        contentSizesArray.splice(0);
      }
      if (application.isTraced(0)) application.trace("<" + this + " Foreground destroy> 3: calling the super destroy.", 0);
      // the step 4 is logged before the super destroy on purpose: that one clears the
      // application reference of this object, so nothing can be traced after it
      if (application.isTraced(0)) application.trace("<" + this + " Foreground destroy> 4: every reference and value should be reset to null, 0 or false.", 0);
      super.destroy();
      contentMultiple = null;
      contentSizesArray = null;
      widgetsLabel = null;
      widgetsList = null;
      widgetListIndex = -1;
      contentsLabel = null;
      contentsListPicker = null;
      widgetMoveIndex = -1;
      widgetToBeMoved = null;
    }
  }
}
