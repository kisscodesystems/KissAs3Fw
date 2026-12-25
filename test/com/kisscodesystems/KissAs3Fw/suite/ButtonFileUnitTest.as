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
 * ButtonFileUnitTest
 * Checks the ButtonFile component.
 *
 * MAIN FEATURES:
 * - a temporary directory of a few files and of a subdirectory is built for this suite and
 *   it is deleted at the end, so the list of the files has known content to be walked
 * - the files given from the outside: the filters decide, and any name is accepted, a name
 *   holding brackets is displayed as it is instead of being taken as a text key
 * - the list of this application: the content of a directory, the opening of a directory,
 *   the picking of a file, and the closing by the code and by the escape key
 * - the dialog of the operating system is never opened: it would wait for an answer
 * - the upload is not started for real, a request left on its way keeps the test
 *   application from closing itself: the events of the file are dispatched on it instead
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextKeys;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonFile;
  import com.kisscodesystems.KissAs3Fw.ui.ListPanel;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  import flash.events.DataEvent;
  import flash.events.Event;
  import flash.events.IOErrorEvent;
  import flash.events.KeyboardEvent;
  import flash.events.ProgressEvent;
  import flash.filesystem.File;
  import flash.filesystem.FileMode;
  import flash.filesystem.FileStream;
  import flash.ui.Keyboard;
  public class ButtonFileUnitTest extends BaseUnitTest
  {
    // the temporary directory of this suite and the events the button has dispatched
    private var directory:File = null;
    private var events:Array = null;
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function ButtonFileUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "ButtonFile";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      createDirectory();
      events = new Array();
      const buttonFile:ButtonFile = new ButtonFile(application);
      addTested(buttonFile);
      listenTo(buttonFile);
      runDefaultTests(buttonFile);
      runSetFileTests(buttonFile);
      runFilterTests(buttonFile);
      runStartDirectoryTests(buttonFile);
      runFileListTests(buttonFile);
      runUploadTests(buttonFile);
      runBaseSpriteTests(buttonFile);
      removeTested(buttonFile);
      events.splice(0);
      directory.deleteDirectory(true);
    }
    /**
     * Checks a button that has just been built: empty, offering every file in the list of
     * this application, starting in the home directory.
     * @param buttonFile the button under test
     */
    private function runDefaultTests(buttonFile:ButtonFile):void
    {
      assertNull("a new button has no file", buttonFile.getFile());
      assertFalse("a new button has no file selected", buttonFile.isFileSelected());
      assertEquals("the label of a new button", labelOf(EnumTextKeys.BUTTON_FILE_BROWSE()), buttonFile.getLabel());
      assertEquals("a new button offers every file", ButtonFile.FILE_FILTER_ALL, buttonFile.getFileFilters()[0]);
      assertTrue("a new button browses in the application", buttonFile.getBrowseInApplication());
      assertEquals("a new button starts in the home directory", File.userDirectory.nativePath, buttonFile.getStartDirectory().nativePath);
      assertFalse("a new button is not browsing", buttonFile.isBrowsing());
      assertEquals("a new button has no upload answer", "", buttonFile.getUploadCompleteData());
      buttonFile.setLabel("Kiss Code Systems");
      assertEquals("the label can not be set from the outside", labelOf(EnumTextKeys.BUTTON_FILE_BROWSE()), buttonFile.getLabel());
      const dwBefore:int = buttonFile.getDw();
      buttonFile.setDw(500);
      assertEquals("getDw is not changed by setDw", dwBefore, buttonFile.getDw());
      buttonFile.setBrowseInApplication(false);
      assertFalse("getBrowseInApplication after setBrowseInApplication(false)", buttonFile.getBrowseInApplication());
      buttonFile.setBrowseInApplication(true);
      assertTrue("getBrowseInApplication after setBrowseInApplication(true)", buttonFile.getBrowseInApplication());
    }
    /**
     * Checks the files given from the outside: any name is taken, a name holding brackets is
     * displayed as it is, and a missing file or a directory is refused.
     * @param buttonFile the button under test
     */
    private function runSetFileTests(buttonFile:ButtonFile):void
    {
      events.splice(0);
      buttonFile.setFile(directory.resolvePath("alpha.txt"));
      assertTrue("a file of a good name is selected", buttonFile.isFileSelected());
      assertEquals("getFile after setFile", "alpha.txt", buttonFile.getFile().name);
      assertEquals("the label tells the file selected", labelOf(EnumTextKeys.BUTTON_FILE_SELECTED(), "alpha.txt"), buttonFile.getLabel());
      assertEquals("the selection is told by the changed event", EnumEvents.EVENT_CHANGED(), events.join(","));
      buttonFile.setFile(directory.resolvePath("any [name].txt"));
      assertTrue("a file of any name is selected", buttonFile.isFileSelected());
      assertEquals("the label keeps the brackets of the name", labelOf(EnumTextKeys.BUTTON_FILE_SELECTED(), "any [name].txt")
        , TextLabel(findElementOfClass(buttonFile, TextLabel)).getBaseTextField().getText());
      buttonFile.setFile(directory.resolvePath("sub"));
      assertFalse("a directory is not selected", buttonFile.isFileSelected());
      buttonFile.setFile(null);
      assertFalse("a null file is not selected", buttonFile.isFileSelected());
      buttonFile.setFile(directory.resolvePath("alpha.txt"));
      buttonFile.destroyFile();
      assertFalse("destroyFile drops the file", buttonFile.isFileSelected());
      assertNull("getFile after destroyFile", buttonFile.getFile());
      assertEquals("the label after destroyFile", labelOf(EnumTextKeys.BUTTON_FILE_BROWSE()), buttonFile.getLabel());
    }
    /**
     * Checks the file filters: a file of an extension they do not offer is refused.
     * @param buttonFile the button under test
     */
    private function runFilterTests(buttonFile:ButtonFile):void
    {
      buttonFile.setFileFilters([ButtonFile.FILE_FILTER_IMAGES]);
      assertEquals("getFileFilters after setFileFilters", ButtonFile.FILE_FILTER_IMAGES, buttonFile.getFileFilters()[0]);
      buttonFile.setFile(directory.resolvePath("alpha.txt"));
      assertFalse("a text is refused by the filter of the images", buttonFile.isFileSelected());
      buttonFile.setFile(directory.resolvePath("beta.png"));
      assertTrue("a picture is offered by the filter of the images", buttonFile.isFileSelected());
      buttonFile.setFileFilters(null);
      assertEquals("a null filter array offers every file", ButtonFile.FILE_FILTER_ALL, buttonFile.getFileFilters()[0]);
      buttonFile.setFileFilters([]);
      assertEquals("an empty filter array offers every file", ButtonFile.FILE_FILTER_ALL, buttonFile.getFileFilters()[0]);
    }
    /**
     * Checks the start directory of the list: only a directory is taken.
     * @param buttonFile the button under test
     */
    private function runStartDirectoryTests(buttonFile:ButtonFile):void
    {
      buttonFile.setStartDirectory(directory);
      assertEquals("getStartDirectory after setStartDirectory", directory.nativePath, buttonFile.getStartDirectory().nativePath);
      buttonFile.setStartDirectory(directory.resolvePath("alpha.txt"));
      assertEquals("a file is not taken as the start directory", directory.nativePath, buttonFile.getStartDirectory().nativePath);
      buttonFile.setStartDirectory(null);
      assertEquals("null is not taken as the start directory", directory.nativePath, buttonFile.getStartDirectory().nativePath);
    }
    /**
     * Checks the list of this application: it opens in the place of the button, a
     * directory is opened by picking it, a file picked closes it, and it can be closed by
     * the code and by the escape key without a file.
     * @param buttonFile the button under test
     */
    private function runFileListTests(buttonFile:ButtonFile):void
    {
      events.splice(0);
      buttonFile.browse();
      assertTrue("browse opens the list", buttonFile.isBrowsing());
      assertFalse("browse drops the file selected before", buttonFile.isFileSelected());
      assertEquals("browse is told by its event", EnumEvents.EVENT_FILE_BROWSE(), events.join(","));
      var fileList:ListPanel = findElementOfClass(buttonFile, ListPanel) as ListPanel;
      assertNotNull("the list stands on the button", fileList);
      if (fileList == null)
      {
        return;
      }
      assertEquals("the content of the start directory, directories first", "..,sub,alpha.txt,any [name].txt,beta.png"
        , fileList.getArrayLabels().join(","));
      assertEquals("the list is as wide as the factor of the config times the font size in use"
        , expectedDw(application.getComponentsConfig().getFileBrowseWidthFactor() * application.getFontSizeInUse())
        , fileList.getDw());
      assertEquals("the button takes the width of the list", fileList.getDw(), buttonFile.getDw());
      assertFalse("the list displays the names as they are", fileList.getTextKeysEnabled());
      assertEquals("the button takes the height of the list", fileList.getDh(), buttonFile.getDh());
      assertFalse("the label of the button is hidden under the list", buttonFile.getContentSprite().visible);
      fileList.setSelectedIndexes([1]);
      assertTrue("picking a directory leaves the list open", buttonFile.isBrowsing());
      assertEquals("picking a directory opens it", "..,gamma.txt", fileList.getArrayLabels().join(","));
      events.splice(0);
      fileList.setSelectedIndexes([1]);
      assertFalse("picking a file closes the list", buttonFile.isBrowsing());
      assertNull("the list is taken off the button", findElementOfClass(buttonFile, ListPanel));
      assertEquals("the file picked in the list is selected", "gamma.txt", buttonFile.getFile().name);
      assertEquals("the file picked in the list is told", EnumEvents.EVENT_CHANGED(), events.join(","));
      assertTrue("the label of the button is displayed again", buttonFile.getContentSprite().visible);
      fileList = null;
      buttonFile.setFileFilters([ButtonFile.FILE_FILTER_TEXTS]);
      buttonFile.browse();
      fileList = findElementOfClass(buttonFile, ListPanel) as ListPanel;
      assertEquals("the list offers the files of the filters only", "..,sub,alpha.txt,any [name].txt"
        , fileList.getArrayLabels().join(","));
      buttonFile.closeFileList();
      assertFalse("closeFileList closes the list", buttonFile.isBrowsing());
      assertFalse("closeFileList picks no file", buttonFile.isFileSelected());
      buttonFile.browse();
      if (application.stage != null)
      {
        application.stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN, true, false, 0, Keyboard.ESCAPE));
        assertFalse("the escape key closes the list", buttonFile.isBrowsing());
      }
      buttonFile.closeFileList();
      buttonFile.setFileFilters(null);
    }
    /**
     * Checks the upload: a missing request is refused, and the events of the file drive
     * the label, the enabled state, the answer and the done and the fail events.
     * @param buttonFile the button under test
     */
    private function runUploadTests(buttonFile:ButtonFile):void
    {
      buttonFile.upload(null);
      assertEquals("an upload without a request or a file does nothing", "", buttonFile.getUploadCompleteData());
      buttonFile.setFile(directory.resolvePath("alpha.txt"));
      const file:File = buttonFile.getFile();
      file.dispatchEvent(new Event(Event.OPEN));
      assertFalse("the button is switched off while uploading", buttonFile.getEnabled());
      file.dispatchEvent(new ProgressEvent(ProgressEvent.PROGRESS, false, false, 50, 200));
      assertEquals("the label tells the progress", labelOf(EnumTextKeys.BUTTON_FILE_UPLOADING(), "25%"), buttonFile.getLabel());
      file.dispatchEvent(new ProgressEvent(ProgressEvent.PROGRESS, false, false, 50, 0));
      assertEquals("an unknown total is no division by zero", labelOf(EnumTextKeys.BUTTON_FILE_UPLOADING(), "0%"), buttonFile.getLabel());
      file.dispatchEvent(new Event(Event.COMPLETE));
      assertEquals("the label tells the end of the upload", labelOf(EnumTextKeys.BUTTON_FILE_UPLOADED(), "alpha.txt"), buttonFile.getLabel());
      assertTrue("the button is switched on after the upload", buttonFile.getEnabled());
      events.splice(0);
      file.dispatchEvent(new DataEvent(DataEvent.UPLOAD_COMPLETE_DATA, false, false, "r=y"));
      assertEquals("the answer of the server is kept", "r=y", buttonFile.getUploadCompleteData());
      assertEquals("the done event is dispatched", EnumEvents.EVENT_FILE_UPLOAD_DONE(), events.join(","));
      events.splice(0);
      file.dispatchEvent(new Event(Event.OPEN));
      file.dispatchEvent(new IOErrorEvent(IOErrorEvent.IO_ERROR));
      assertTrue("the error of the upload is kept", buttonFile.getUploadCompleteData().indexOf("ioError") != -1);
      assertTrue("the button is switched on after a failed upload", buttonFile.getEnabled());
      assertEquals("the fail event is dispatched", EnumEvents.EVENT_FILE_UPLOAD_FAIL(), events.join(","));
      events.splice(0);
      file.dispatchEvent(new Event(Event.CANCEL));
      assertFalse("a cancel drops the file", buttonFile.isFileSelected());
      assertEquals("the cancel event is dispatched", EnumEvents.EVENT_FILE_BROWSE_CANCEL(), events.join(","));
    }
    /**
     * Builds the temporary directory of this suite: four files, one of them of a name holding
     * a space and brackets, and a subdirectory of one more file.
     */
    private function createDirectory():void
    {
      directory = File.createTempDirectory();
      writeFile(directory.resolvePath("alpha.txt"));
      writeFile(directory.resolvePath("beta.png"));
      writeFile(directory.resolvePath("any [name].txt"));
      directory.resolvePath("sub").createDirectory();
      writeFile(directory.resolvePath("sub").resolvePath("gamma.txt"));
    }
    /**
     * Writes a file of a few bytes.
     * @param file the file to be written
     */
    private function writeFile(file:File):void
    {
      const fileStream:FileStream = new FileStream();
      fileStream.open(file, FileMode.WRITE);
      fileStream.writeUTFBytes("Kiss Code Systems");
      fileStream.close();
    }
    /**
     * Returns the label the button displays for the given state: the text of the text key
     * in the current language, and the given text after it.
     * @param textKey the text key of the state
     * @param text the text standing after it
     */
    private function labelOf(textKey:String, text:String = ""):String
    {
      const stateText:String = application.getLabelManager().getLabel(textKey);
      return text == "" ? stateText : stateText + " " + text;
    }
    /**
     * Collects every event of the button this suite checks.
     * @param buttonFile the button under test
     */
    private function listenTo(buttonFile:ButtonFile):void
    {
      buttonFile.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), eventArrived);
      buttonFile.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_FILE_BROWSE(), eventArrived);
      buttonFile.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_FILE_BROWSE_CANCEL(), eventArrived);
      buttonFile.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_FILE_UPLOAD_DONE(), eventArrived);
      buttonFile.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_FILE_UPLOAD_FAIL(), eventArrived);
    }
    /**
     * Notes the type of an event of the button.
     * @param e the event
     */
    private function eventArrived(e:Event):void
    {
      events.push(e.type);
    }
  }
}
