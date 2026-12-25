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
 * ListPicker.
 * A button displaying the selected item of a list that opens below it.
 *
 * MAIN FEATURES:
 * - the label of the button is the label of the selected item, together with its icon
 * - the icons can be emojis instead, the flags of the countries for example
 * - exactly one item is selected, the list of the items can not be left empty
 * - the list opens on a click and closes as soon as an item has been selected
 * - the closed picker is as tall as its label, the open one is as tall as its list
 * - a key released while the list is open scrolls that list to the next item starting with
 *   the character of that key, case insensitively, and back to the first such item after
 *   the last one
 */
package com.kisscodesystems.KissAs3Fw.ui
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.base.BaseOpen;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextTypes;
  import com.kisscodesystems.KissAs3Fw.ui.ListPanel;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import flash.events.Event;
  import flash.events.KeyboardEvent;
  public class ListPicker extends BaseOpen
  {
    private var textLabel:TextLabel = null;
    private var list:ListPanel = null;
    private var eventChanged:Event = null;
    // the character of the key last released on the open list and the index of the item
    // that key has scrolled that list to: the same character again goes to the next item
    private var keyJumpChar:String = "";
    private var keyJumpIndex:int = -1;
    /**
     * Constructs the ListPicker object and builds up its label and its list.
     * @param applicationRef the main application reference
     */
    public function ListPicker(applicationRef:Application):void
    {
      super(applicationRef);
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker> applicationRef: " + applicationRef, 0);
      eventChanged = new Event(EnumEvents.EVENT_CHANGED());
      textLabel = new TextLabel(application);
      textLabel.setPaddingEnabled(false);
      baseWorkingButton.getContentSprite().addChild(textLabel);
      reposResizeLabel();
      textLabel.setType(EnumTextTypes.TEXT_TYPE_MID());
      list = new ListPanel(application);
      contentSprite.addChild(list);
      list.setMultiple(false);
      list.setCanBeEmpty(false);
      list.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), selectedItemChanged);
      list.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), listResized);
      textLabel.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), resize);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_PADDING_CHANGED(), resize);
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker> constructed.", 1);
    }
    /**
     * Returns the text type of the label of this picker.
     */
    public function getTextType():String
    {
      return textLabel.getType();
    }
    /**
     * Returns the displayed text of the label of this picker.
     */
    public function getText():String
    {
      return textLabel.getBaseTextField().getText();
    }
    /**
     * Returns the index of the selected item, minus one when there is nothing selected.
     */
    public function getSelectedIndex():int
    {
      return list.getSelectedIndexes()[0];
    }
    /**
     * Selects the item of the given index.
     * @param index the index of the item to be selected
     * @param fireChangedEvent whether the changed event has to be dispatched. A selection
     *                         made by the code of the application instead of the one using
     *                         it has to be a silent one: the caller knows the new value
     *                         already, and an event of it would be taken as a user action
     */
    public function setSelectedIndex(index:int, fireChangedEvent:Boolean = true):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setSelectedIndex> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setSelectedIndex> index: " + index, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setSelectedIndex> fireChangedEvent: " + fireChangedEvent, 0);
      if (getSelectedIndex() != index)
      {
        list.setSelectedIndexes([index], fireChangedEvent);
        if (!fireChangedEvent)
        {
          // the changed event of the list is the one refreshing the button of this
          // picker, and that event has not been dispatched, so it is refreshed here
          displaySelectedItem();
        }
        if (index < 0)
        {
          textLabel.destIcon();
        }
      }
    }
    /**
     * Drops the selection of this picker and empties its label.
     */
    public function clearSelectedIndex():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker clearSelectedIndex> called.", 1);
      list.clearSelectedIndexes();
      textLabel.destIcon();
      textLabel.setLabel("");
    }
    /**
     * Returns the value of the selected item, an empty string when there is nothing selected.
     */
    public function getSelectedValue():String
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker getSelectedValue> called.", 1);
      if (getSelectedIndex() != -1 && list != null)
      {
        if (list.getArrayValues() != null)
        {
          if (getSelectedIndex() < list.getArrayValues().length)
          {
            return list.getArrayValues()[getSelectedIndex()];
          }
        }
      }
      return "";
    }
    /**
     * Tells whether the changed event has to be dispatched on every selection, or only when
     * the selected item really changes, which is the default.
     * @param b true if every selection has to dispatch the changed event
     */
    public function setAlwaysDispatchSelectedEvent(b:Boolean):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setAlwaysDispatchSelectedEvent> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setAlwaysDispatchSelectedEvent> b: " + b, 0);
      if (list != null)
      {
        list.setAlwaysDispatchSelectedEvent(b);
      }
    }
    /**
     * Tells whether the icon types of the items of this picker are emoji types.
     */
    public function getIconsAsEmojis():Boolean
    {
      return list.getIconsAsEmojis();
    }
    /**
     * Sets whether the icon types of the items of this picker are emoji types, and displays
     * the list and the selected item again that way.
     * @param b true to display the icon types as emojis
     */
    public function setIconsAsEmojis(b:Boolean):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setIconsAsEmojis> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setIconsAsEmojis> b: " + b, 0);
      list.setIconsAsEmojis(b);
      displaySelectedItem();
    }
    /**
     * Sets the number of the items the open list displays at the same time.
     * @param num the number of the elements to be displayed
     */
    public function setNumOfElements(num:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setNumOfElements> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setNumOfElements> num: " + num, 0);
      list.setNumOfElements(num);
    }
    /**
     * Gives the items of the list of this picker.
     * @param labels the text codes of the items
     * @param values the values of the items
     * @param icons the icon types of the items, or their emoji types when the icon types
     *              are emoji types, no icon at all when it is null
     */
    public function setArrays(labels:Array, values:Array, icons:Array = null):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setArrays> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setArrays> labels: " + labels, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setArrays> values: " + values, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setArrays> icons: " + icons, 0);
      list.setArrays(labels, values, icons);
    }
    /**
     * Returns the text codes of the items of the list of this picker.
     */
    public function getArrayLabels():Array
    {
      return list.getArrayLabels();
    }
    /**
     * Returns the values of the items of the list of this picker.
     */
    public function getArrayValues():Array
    {
      return list.getArrayValues();
    }
    /**
     * Opens the list of this picker, scrolled to the selected item. The list is opened
     * before this picker takes its height: that height may resize the content holding this
     * picker, and that content may give this picker a new width (a scroll coming alive
     * keeps its content out from under its side strips), which resizes the label. A picker
     * not open yet would take the height of its label back by it, so the content would
     * be laid out to a closed picker under its open list.
     */
    override public function open():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker open> called.", 1);
      list.setStartIndex(Math.min(list.getArrayLabels().length - list.getNumOfElements(), getSelectedIndex()));
      super.open();
      super.setDh(contentSprite.getDh());
      // every opening starts the jumping over again, from the first item of a character
      keyJumpChar = "";
      keyJumpIndex = -1;
      if (stage != null)
      {
        stage.addEventListener(KeyboardEvent.KEY_UP, stageKeyUp, false, 0, true);
      }
    }
    /**
     * Closes the list of this picker and takes the height of its label back.
     */
    override public function close():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker close> called.", 1);
      if (stage != null)
      {
        stage.removeEventListener(KeyboardEvent.KEY_UP, stageKeyUp);
      }
      super.close();
      dhToLabel();
    }
    /**
     * Sets the width of this picker, of its label and of its list.
     * @param newdw the new width
     */
    override public function setDw(newdw:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setDw> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setDw> newdw: " + newdw, 0);
      if (getDw() != newdw)
      {
        super.setDw(newdw);
        reposResizeLabel();
        list.setDw(getDw());
      }
    }
    /**
     * The height of this picker comes from its label or from its open list, so it does
     * nothing.
     * @param newdh the new height
     */
    override public function setDh(newdh:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setDh> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setDh> newdh: " + newdh, 0);
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setDh> do nothing.", 1);
    }
    /**
     * The height of this picker comes from its label or from its open list, so it does
     * nothing.
     * @param newdw the new width
     * @param newdh the new height
     */
    override public function setDwh(newdw:int, newdh:int):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setDwh> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setDwh> newdw: " + newdw, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker setDwh> newdh: " + newdh, 0);
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker setDwh> do nothing.", 1);
    }
    /**
     * Tells whether the item of the given index can be scrolled to by a key, see stageKeyUp.
     * Every item can be, an extender of this picker can leave some of them out: a heading
     * item asking for a selection, for example.
     * @param index the index of the item
     * @return true if that item can be scrolled to by a key
     */
    protected function isKeyJumpTarget(index:int):Boolean
    {
      return true;
    }
    /**
     * Scrolls the open list to the next item whose displayed text starts with the character
     * of the key that has been released, case insensitively. The first press of a character
     * goes to the first such item, every further press of the very same character to the
     * next one, and the press after the last one to the first one again. A key without a
     * character, a key pressed together with the control, the alt or the command key, and a
     * character that no item starts with do nothing.
     * @param e the key up event of the stage
     */
    private function stageKeyUp(e:KeyboardEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker stageKeyUp> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker stageKeyUp> e: " + e, 0);
      if (e.charCode <= 32 || e.ctrlKey || e.altKey || e.commandKey)
      {
        if (application.isTraced(1)) application.trace("<" + this + " ListPicker stageKeyUp> no character to jump to.", 1);
        return;
      }
      const char:String = String.fromCharCode(e.charCode).toLowerCase();
      const labels:Array = list.getArrayLabels();
      var firstIndex:int = -1;
      var nextIndex:int = -1;
      for (var i:int = 0; i < labels.length; i++)
      {
        if (isKeyJumpTarget(i) && getDisplayedLabel(labels[i]).charAt(0).toLowerCase() == char)
        {
          if (firstIndex == -1)
          {
            firstIndex = i;
          }
          if (nextIndex == -1 && char == keyJumpChar && i > keyJumpIndex)
          {
            nextIndex = i;
          }
        }
      }
      if (firstIndex == -1)
      {
        if (application.isTraced(1)) application.trace("<" + this + " ListPicker stageKeyUp> no item starts with: " + char, 1);
        return;
      }
      keyJumpChar = char;
      keyJumpIndex = nextIndex != -1 ? nextIndex : firstIndex;
      list.setStartIndex(keyJumpIndex);
    }
    /**
     * Returns the text the given label of an item is displayed with: a text key standing at
     * the beginning of it is resolved in the current language, unless the list displays its
     * labels as they are.
     * @param label the text code of an item
     * @return the displayed text of that item
     */
    private function getDisplayedLabel(label:String):String
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker getDisplayedLabel> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker getDisplayedLabel> label: " + label, 0);
      const keyEndIndex:int = label != null ? label.indexOf("]") : -1;
      if (keyEndIndex > 0 && label.charAt(0) == "[" && list.getTextKeysEnabled())
      {
        return application.getLabelManager().getLabel(label.substring(0, keyEndIndex + 1)) + label.substring(keyEndIndex + 1);
      }
      return label != null ? label : "";
    }
    /**
     * Closes the list and displays the label and the icon of the item that has been selected.
     * @param e the changed event of the list
     */
    private function selectedItemChanged(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker selectedItemChanged> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker selectedItemChanged> e: " + e, 0);
      close();
      displaySelectedItem();
      dispatchEventChanged();
    }
    /**
     * Displays the label and the icon or the emoji of the selected item on the button of
     * this picker, or an empty label when there is nothing selected. A silent selection
     * comes here as well: the newly selected item has to be displayed whoever has selected
     * it. An item without an icon takes the icon of the previous one away.
     */
    private function displaySelectedItem():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker displaySelectedItem> called.", 1);
      if (getSelectedIndex() != -1)
      {
        textLabel.setLabel(list.getArrayLabels()[getSelectedIndex()]);
        const iconType:String = list.getArrayIcons() != null ? list.getArrayIcons()[getSelectedIndex()] : null;
        if (iconType != null && iconType != "" && list.getIconsAsEmojis())
        {
          textLabel.setEmoji(iconType);
        }
        else if (iconType != null && iconType != "")
        {
          textLabel.setIcon(iconType);
        }
        else
        {
          textLabel.destIcon();
        }
      }
      else
      {
        textLabel.destIcon();
        textLabel.setLabel("");
      }
    }
    /**
     * Takes the dimensions of the resized list, and the height of it as well when the list
     * is the open one at the moment.
     * @param e the dimensions changed event of the list
     */
    private function listResized(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker listResized> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker listResized> e: " + e, 0);
      contentSprite.setDwh(list.getDw(), list.getDh());
      if (isOpened())
      {
        super.setDwh(list.getDw(), list.getDh());
      }
    }
    /**
     * Takes the height of the label back after the label or the padding has been changed,
     * but only while the list is closed, because an open list owns the height.
     * @param e the dimensions changed event of the label or the padding changed event
     */
    private function resize(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker resize> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker resize> e: " + e, 0);
      if (application != null && !isOpened())
      {
        dhToLabel();
        reposResizeLabel();
      }
    }
    /**
     * Sets the height of this picker to the height its label needs.
     */
    private function dhToLabel():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker dhToLabel> called.", 1);
      super.setDh(textLabel.getDh() + 2 * application.getDynamicsConfig().getAppPadding());
    }
    /**
     * Repositions and resizes the label of this picker inside the button of it.
     */
    private function reposResizeLabel():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker reposResizeLabel> called.", 1);
      const padding:int = application.getDynamicsConfig().getAppPadding();
      textLabel.setMaxWidth(getDw() - 2 * padding, false);
      textLabel.setCxy(padding, padding);
    }
    /**
     * Dispatches the changed event of this picker.
     */
    private function dispatchEventChanged():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker dispatchEventChanged> called.", 1);
      if (getBaseEventDispatcher() != null)
      {
        getBaseEventDispatcher().dispatchEvent(eventChanged);
      }
    }
    /**
     * Frees all listeners, events and references held by this picker.
     */
    override public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ListPicker destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker destroy> unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher()", 0);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_PADDING_CHANGED(), resize);
      if (stage != null)
      {
        stage.removeEventListener(KeyboardEvent.KEY_UP, stageKeyUp);
      }
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker destroy> free up everything: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.", 0);
      eventChanged.stopImmediatePropagation();
      if (application.isTraced(0)) application.trace("<" + this + " ListPicker destroy> calling the super destroy and clearing everything.", 0);
      super.destroy();
      textLabel = null;
      list = null;
      eventChanged = null;
      keyJumpChar = null;
      keyJumpIndex = 0;
    }
  }
}
