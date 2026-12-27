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
 * ListPickerUnitTest
 * Checks the ListPicker component.
 *
 * MAIN FEATURES:
 * - the label of the selected item arrives onto the button of this picker
 * - the list opens and closes, and the height of the label comes back on closing
 * - a picker narrowed by its holder while it opens (a scroll coming alive by its height
 *   keeps its content out from under its side strips) stays as tall as its open list
 * - the selection reports every change of it, but the clearing of it reports nothing
 * - the icon of the selected item follows the selection, and it can be an emoji as well
 * - a key released on the open list scrolls it to the next item starting with that
 *   character, case insensitively and round, and does nothing on a closed list
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEmojis;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumIcons;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextTypes;
  import com.kisscodesystems.KissAs3Fw.ui.ListPicker;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  import flash.display.DisplayObjectContainer;
  import flash.events.Event;
  import flash.events.KeyboardEvent;
  public class ListPickerUnitTest extends BaseUnitTest
  {
    private var changedCount:int = 0;
    // the picker narrowed by its first resize, and the width it is narrowed to, 0 for none
    private var narrowed:ListPicker = null;
    private var narrowDw:int = 0;
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function ListPickerUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "ListPicker";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      changedCount = 0;
      const listPicker:ListPicker = new ListPicker(application);
      addTested(listPicker);
      listPicker.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), listPickerChanged);
      // a fresh picker is a closed one that has nothing selected
      assertFalse("isOpened of a fresh ListPicker", listPicker.isOpened());
      assertEquals("getTextType of a fresh ListPicker"
        , EnumTextTypes.TEXT_TYPE_MID(), listPicker.getTextType());
      assertEquals("getSelectedIndex of a fresh ListPicker", -1, listPicker.getSelectedIndex());
      assertEquals("getSelectedValue of a fresh ListPicker", "", listPicker.getSelectedValue());
      // the width is taken, the height comes from the label of the button
      listPicker.setDw(240);
      assertEquals("getDw after setDw(240)", expectedDw(240), listPicker.getDw());
      // the items of the list of this picker
      const labels:Array = ["the item 0", "the item 1", "the item 2"
        , "the item 3", "the item 4", "the item 5"];
      const values:Array = ["value0", "value1", "value2", "value3", "value4", "value5"];
      // every second item carries an icon, so the label of the button has to display one as
      // well as it has to stand without one
      const icons:Array = [EnumIcons.ok1(), "", EnumIcons.ok1(), "", EnumIcons.ok1(), ""];
      listPicker.setNumOfElements(3);
      listPicker.setArrays(labels, values, icons);
      assertEquals("getArrayLabels holds every item", 6, listPicker.getArrayLabels().length);
      assertEquals("the first item of getArrayLabels", "the item 0", listPicker.getArrayLabels()[0]);
      assertEquals("the first item of getArrayValues", "value0", listPicker.getArrayValues()[0]);
      // the label of the selected item arrives onto the button of this picker
      listPicker.setSelectedIndex(2);
      assertEquals("getSelectedIndex after setSelectedIndex(2)", 2, listPicker.getSelectedIndex());
      assertEquals("getSelectedValue of the selected item", "value2", listPicker.getSelectedValue());
      assertEquals("getText of the label of the button", "the item 2", listPicker.getText());
      const buttonLabel:TextLabel = findElementOfClass(listPicker, TextLabel) as TextLabel;
      assertEquals("the icon of the selected item on the button", EnumIcons.ok1(), buttonLabel.getIconType());
      assertEquals("one changed event after a set of the selection", 1, changedCount);
      // the very same index changes nothing
      listPicker.setSelectedIndex(2);
      assertEquals("the very same index dispatches no changed event", 1, changedCount);
      // a silent selection reaches the button of this picker as well, only the changed
      // event of it stays away: a displayed value has to be the selected one in every case
      listPicker.setSelectedIndex(1, false);
      assertEquals("getSelectedIndex after a silent setSelectedIndex(1)", 1, listPicker.getSelectedIndex());
      assertEquals("getText of the button after a silent setSelectedIndex", "the item 1", listPicker.getText());
      // an item without an icon takes the icon of the item selected before it away
      assertEquals("an item without an icon leaves no icon on the button", "", buttonLabel.getIconType());
      assertEquals("getSelectedValue after a silent setSelectedIndex", "value1", listPicker.getSelectedValue());
      assertEquals("no changed event after a silent setSelectedIndex", 1, changedCount);
      listPicker.setSelectedIndex(2, false);
      // an index that no item belongs to is dropped, and the list of this picker is not
      // allowed to stand empty, so its very first item stays the selected one
      listPicker.setSelectedIndex(99);
      assertEquals("getSelectedIndex after an index that no item belongs to"
        , 0, listPicker.getSelectedIndex());
      assertEquals("getText after an index that no item belongs to"
        , "the item 0", listPicker.getText());
      assertEquals("two changed events after the dropped index", 2, changedCount);
      listPicker.setSelectedIndex(4);
      assertEquals("getSelectedValue after the selection has come back", "value4", listPicker.getSelectedValue());
      // the icon types can be emoji types instead, and the button follows that at once
      assertFalse("getIconsAsEmojis of a fresh ListPicker", listPicker.getIconsAsEmojis());
      listPicker.setArrays(labels, values, [EnumEmojis.flags_hungary(), "", EnumEmojis.flags_hungary(), ""
        , EnumEmojis.flags_hungary(), ""]);
      listPicker.setSelectedIndex(4, false);
      listPicker.setIconsAsEmojis(true);
      assertTrue("getIconsAsEmojis after setIconsAsEmojis(true)", listPicker.getIconsAsEmojis());
      assertEquals("the emoji of the selected item on the button", EnumEmojis.flags_hungary(), buttonLabel.getEmojiType());
      assertEquals("no icon type next to that emoji", "", buttonLabel.getIconType());
      listPicker.setSelectedIndex(5, false);
      assertEquals("an item without an emoji leaves no emoji on the button", "", buttonLabel.getEmojiType());
      listPicker.setIconsAsEmojis(false);
      assertFalse("getIconsAsEmojis after setIconsAsEmojis(false)", listPicker.getIconsAsEmojis());
      listPicker.setArrays(labels, values, icons);
      listPicker.setSelectedIndex(4);
      // the open picker is as tall as its list, the closed one as tall as its label
      const closedDh:int = listPicker.getDh();
      listPicker.open();
      assertTrue("isOpened after open", listPicker.isOpened());
      assertTrue("the open ListPicker is taller than its label", listPicker.getDh() > closedDh);
      listPicker.close();
      assertFalse("isOpened after close", listPicker.isOpened());
      assertEquals("the closed ListPicker is as tall as its label again", closedDh, listPicker.getDh());
      runNarrowedOnOpenTests(listPicker, closedDh);
      // the height comes from the label or from the open list, so its setters do nothing
      listPicker.setDh(900);
      listPicker.setDwh(900, 900);
      assertEquals("setDh and setDwh do not change the height", closedDh, listPicker.getDh());
      assertEquals("setDwh does not change the width", expectedDw(240), listPicker.getDw());
      // the changed event can be asked for on every selection
      listPicker.setAlwaysDispatchSelectedEvent(true);
      listPicker.setAlwaysDispatchSelectedEvent(false);
      // the clearing of the selection empties the label and reports nothing
      changedCount = 0;
      listPicker.clearSelectedIndex();
      assertEquals("getSelectedIndex after clearSelectedIndex", -1, listPicker.getSelectedIndex());
      assertEquals("getText after clearSelectedIndex", "", listPicker.getText());
      assertEquals("getSelectedValue after clearSelectedIndex", "", listPicker.getSelectedValue());
      assertEquals("the clearing of the selection dispatches no changed event", 0, changedCount);
      runKeyJumpTests(listPicker);
      runBaseSpriteTests(listPicker);
      listPicker.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_CHANGED(), listPickerChanged);
      removeTested(listPicker);
    }
    /**
     * The height the picker takes on opening may resize the content holding it, and that
     * content may give it a new width, narrowing its label: the open picker stays as tall
     * as its list, and the closed one is as tall as its label again.
     * @param listPicker the tested picker, closed, as wide as 240
     * @param closedDh the height of the closed picker
     */
    private function runNarrowedOnOpenTests(listPicker:ListPicker, closedDh:int):void
    {
      listPicker.open();
      const openDh:int = listPicker.getDh();
      listPicker.close();
      narrowed = listPicker;
      narrowDw = 60;
      listPicker.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), narrowOnce);
      listPicker.open();
      listPicker.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), narrowOnce);
      assertEquals("narrowed while it opens", expectedDw(60), listPicker.getDw());
      assertEquals("narrowed while it opens: as tall as its open list", openDh, listPicker.getDh());
      listPicker.close();
      assertTrue("closed: as tall as its narrowed label", listPicker.getDh() >= closedDh && listPicker.getDh() < openDh);
      narrowDw = 0;
      narrowed = null;
      listPicker.setDw(240);
      assertEquals("as wide as before", expectedDw(240), listPicker.getDw());
      assertEquals("as tall as before", closedDh, listPicker.getDh());
    }
    /**
     * Narrows the resized picker to narrowDw once, the way a content holding it does.
     * @param e the dimensions changed event of the picker
     */
    private function narrowOnce(e:Event):void
    {
      if (narrowDw > 0)
      {
        const dw:int = narrowDw;
        narrowDw = 0;
        narrowed.setDw(dw);
      }
    }
    /**
     * A key released on the open list scrolls it to the next item starting with the
     * character of that key, whatever its case, and after the last such item back to the
     * first one. Nothing else happens: the selection stays where it is.
     * @param listPicker the tested picker
     */
    private function runKeyJumpTests(listPicker:ListPicker):void
    {
      listPicker.setNumOfElements(3);
      listPicker.setArrays(["Apple", "banana", "Avocado", "cherry", "Blueberry", "apricot", "date", "fig"]
        , ["v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7"]);
      listPicker.setSelectedIndex(6, false);
      listPicker.open();
      // the list can not scroll beyond its last item, so it opens one row above the selected one
      assertEquals("the open list starts as close to the selected item as it can", "apricot", getTopRowLabel(listPicker));
      releaseKey("a");
      assertEquals("the first press of a character goes to its first item", "Apple", getTopRowLabel(listPicker));
      releaseKey("A");
      assertEquals("the second press goes to the second item, whatever its case", "Avocado", getTopRowLabel(listPicker));
      releaseKey("a");
      assertEquals("the third press goes to the third item", "apricot", getTopRowLabel(listPicker));
      releaseKey("a");
      assertEquals("the press after the last item goes to the first one again", "Apple", getTopRowLabel(listPicker));
      releaseKey("B");
      assertEquals("another character goes to its own first item", "banana", getTopRowLabel(listPicker));
      releaseKey("x");
      assertEquals("a character no item starts with changes nothing", "banana", getTopRowLabel(listPicker));
      releaseKey("c", true);
      assertEquals("a key held with the control key changes nothing", "banana", getTopRowLabel(listPicker));
      assertEquals("the keys change no selection", 6, listPicker.getSelectedIndex());
      listPicker.close();
      releaseKey("c");
      listPicker.open();
      assertEquals("a closed list does not follow the keys", "apricot", getTopRowLabel(listPicker));
      releaseKey("b");
      assertEquals("an opening starts the jumping over again", "banana", getTopRowLabel(listPicker));
      listPicker.close();
    }
    /**
     * Releases the key of the given character on the stage, the way the keyboard does it.
     * @param char the character of the key
     * @param ctrl true if the control key is held down together with it
     */
    private function releaseKey(char:String, ctrl:Boolean = false):void
    {
      application.stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP, true, false
        , char.charCodeAt(0), char.toUpperCase().charCodeAt(0), 0, ctrl));
    }
    /**
     * Returns the text code of the item standing in the top row of the list of the given
     * picker: the label of the button is the first label of that picker, the rows follow it.
     * @param picker the tested picker
     */
    private function getTopRowLabel(picker:DisplayObjectContainer):String
    {
      return TextLabel(findElementsOfClass(picker, TextLabel)[1]).getLabel();
    }
    /**
     * Counts the changed events of the tested picker.
     * @param e the changed event
     */
    private function listPickerChanged(e:Event):void
    {
      changedCount++;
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
      changedCount = 0;
      narrowed = null;
      narrowDw = 0;
    }
  }
}
