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
 * ButtonFile.
 * A button picking one file of the device, to be uploaded to a server for example.
 *
 * MAIN FEATURES:
 * - the label of the button tells the state: the file can be browsed for, the name of the
 *   file that has been picked, the progress of its upload and the end of that upload
 * - the file is browsed for in a list built inside this application by default: that list
 *   opens in the place of the button, as wide as the fileBrowseWidthFactor of the
 *   ComponentsConfig times the font size in use, and it follows every change of that font
 *   size while it is open. It starts in the start directory, a directory of it
 *   is opened by picking it and the parent directory by the first item of it. A click
 *   outside of it, the tab or the escape key closes it without a file
 * - the dialog of the operating system can be used instead of that list
 * - the file filters decide the files that are offered, and the name of the file picked
 *   has to match the regular expression of the file names of the ComponentsConfig as well,
 *   which lets any name through by default: a file of a name it refuses is dropped and the
 *   button stands empty again
 * - the names are displayed as they are: a name holding brackets is not taken as a text key,
 *   neither on the label nor in the list
 * - a file can be given from the outside as well, for example a picture taken by a camera
 * - the file picked can be uploaded with a url request, and the answer of the server is
 *   kept after the upload: the done and the fail event tell which one has happened
 * - it asks for the permission of the files when it reaches the stage: the list of this
 *   application reads the directories of the device
 */
package com.kisscodesystems.KissAs3Fw.ui
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumIcons;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextKeys;
  import flash.events.DataEvent;
  import flash.events.Event;
  import flash.events.HTTPStatusEvent;
  import flash.events.IOErrorEvent;
  import flash.events.KeyboardEvent;
  import flash.events.MouseEvent;
  import flash.events.ProgressEvent;
  import flash.events.SecurityErrorEvent;
  import flash.filesystem.File;
  import flash.net.FileFilter;
  import flash.net.URLRequest;
  import flash.ui.Keyboard;
  public class ButtonFile extends ButtonText
  {
    // the file filters an application can pick of: their descriptions are displayed by the
    // dialog of the operating system only
    public static const FILE_FILTER_ALL:FileFilter = new FileFilter("All Files (*.*)", "*.*");
    public static const FILE_FILTER_IMAGES:FileFilter = new FileFilter("Images (*.jpg, *.jpeg, *.gif, *.png, *.bmp)", "*.jpg; *.jpeg; *.gif; *.png; *.bmp");
    public static const FILE_FILTER_TEXTS:FileFilter = new FileFilter("Text Files (*.txt, *.rtf, *.log)", "*.txt; *.rtf; *.log");
    public static const FILE_FILTER_PDFS:FileFilter = new FileFilter("Pdf Files (*.pdf)", "*.pdf");
    public static const FILE_FILTER_DOCUMENTS:FileFilter = new FileFilter("Document Files (*.doc, *.docx, *.odt)", "*.doc; *.docx; *.odt");
    public static const FILE_FILTER_PRESENTATIONS:FileFilter = new FileFilter("Presentation Files (*.ppt, *.pptx, *.odp)", "*.ppt; *.pptx; *.odp");
    public static const FILE_FILTER_SPREADSHEETS:FileFilter = new FileFilter("Spreadsheet Files (*.xls, *.xlsx, *.ods)", "*.xls; *.xlsx; *.ods");
    public static const FILE_FILTER_COMPRESSED:FileFilter = new FileFilter("Compressed Files (*.zip, *.rar, *.tar, *.gz)", "*.zip; *.rar; *.tar; *.gz");
    // the file picked, null when there is none
    private var file:File = null;
    // the list the file is browsed for in, there is one only while it is open
    private var fileList:ListPanel = null;
    // the directory that list starts in
    private var startDirectory:File = null;
    // the file filters the files are offered by
    private var fileFilters:Array = null;
    // true: the list of this application, false: the dialog of the operating system
    private var browseInApplication:Boolean = true;
    // the regular expression every name of a file picked has to match
    private var fileNameRegExp:RegExp = null;
    // the state the label displays: its text key and the text standing after it
    private var labelTextKey:String = "";
    private var labelText:String = "";
    // the answer of the server after an upload, or the error that upload has ended with
    private var uploadCompleteData:String = "";
    private var eventChanged:Event = null;
    private var eventFileBrowse:Event = null;
    private var eventFileBrowseCancel:Event = null;
    private var eventFileUploadDone:Event = null;
    private var eventFileUploadFail:Event = null;
    /**
     * Constructs the ButtonFile object: an empty button with the icon of a file, offering
     * every file of the home directory of the one using the device.
     * @param applicationRef the main application reference
     */
    public function ButtonFile(applicationRef:Application):void
    {
      super(applicationRef);
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile> applicationRef: " + applicationRef, 0);
      fileNameRegExp = new RegExp(application.getComponentsConfig().getRegexpStrFilename());
      fileFilters = [FILE_FILTER_ALL];
      startDirectory = File.userDirectory;
      eventChanged = new Event(EnumEvents.EVENT_CHANGED());
      eventFileBrowse = new Event(EnumEvents.EVENT_FILE_BROWSE());
      eventFileBrowseCancel = new Event(EnumEvents.EVENT_FILE_BROWSE_CANCEL());
      eventFileUploadDone = new Event(EnumEvents.EVENT_FILE_UPLOAD_DONE());
      eventFileUploadFail = new Event(EnumEvents.EVENT_FILE_UPLOAD_FAIL());
      setIcon(EnumIcons.file());
      // a name of a file may hold brackets, so the label resolves no text key by itself:
      // the text key of the state is resolved by this class, see the displayLabel below
      textLabel.getBaseTextField().setTextKeysEnabled(false);
      displayLabel(EnumTextKeys.BUTTON_FILE_BROWSE());
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_FONT_SIZE_CHANGED(), fontSizeChanged);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_LANG_CHANGED(), langChanged);
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile> constructed.", 1);
    }
    /**
     * Returns the file picked, null when there is none.
     */
    public function getFile():File
    {
      return file;
    }
    /**
     * Gives this button a file from the outside, for example a picture a camera has taken.
     * A file the filters or the regular expression of the names do not let through is
     * dropped, and this button stands empty then.
     * @param newFile the file to be picked
     */
    public function setFile(newFile:File):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile setFile> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile setFile> newFile: " + (newFile == null ? null : newFile.nativePath), 0);
      destroyFile();
      if (newFile == null || newFile.isDirectory || !fileHasGoodExtension(newFile.name))
      {
        if (application.isTraced(6)) application.trace("<" + this + " ButtonFile setFile> this file is not offered by the filters!", 6);
        return;
      }
      file = newFile;
      addFileListeners();
      fileSelected(null);
    }
    /**
     * Tells whether there is a file picked.
     */
    public function isFileSelected():Boolean
    {
      return file != null;
    }
    /**
     * Drops the file picked and the answer of its upload, so this button stands empty.
     */
    public function destroyFile():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile destroyFile> called.", 1);
      uploadCompleteData = "";
      displayLabel(EnumTextKeys.BUTTON_FILE_BROWSE());
      removeFileListeners();
      file = null;
    }
    /**
     * Returns the file filters the files are offered by.
     */
    public function getFileFilters():Array
    {
      return fileFilters;
    }
    /**
     * Sets the file filters the files are offered by, see the FILE_FILTER_ constants. An
     * empty or a null array offers every file.
     * @param newFileFilters the array of the FileFilter objects
     */
    public function setFileFilters(newFileFilters:Array):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile setFileFilters> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile setFileFilters> newFileFilters: " + newFileFilters, 0);
      fileFilters = newFileFilters == null || newFileFilters.length == 0 ? [FILE_FILTER_ALL] : newFileFilters;
    }
    /**
     * Tells whether the file is browsed for in the list of this application, and not in
     * the dialog of the operating system.
     */
    public function getBrowseInApplication():Boolean
    {
      return browseInApplication;
    }
    /**
     * Sets where the file is browsed for: in the list of this application, or in the dialog
     * of the operating system.
     * @param b true for the list of this application
     */
    public function setBrowseInApplication(b:Boolean):void
    {
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile setBrowseInApplication> b: " + b, 0);
      browseInApplication = b;
    }
    /**
     * Returns the directory the list of this application starts in.
     */
    public function getStartDirectory():File
    {
      return startDirectory;
    }
    /**
     * Sets the directory the list of this application starts in. Anything that is not a
     * directory is refused.
     * @param directory the directory to start in
     */
    public function setStartDirectory(directory:File):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile setStartDirectory> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile setStartDirectory> directory: " + (directory == null ? null : directory.nativePath), 0);
      if (directory == null || !directory.isDirectory)
      {
        if (application.isTraced(6)) application.trace("<" + this + " ButtonFile setStartDirectory> this is not a directory!", 6);
        return;
      }
      startDirectory = directory;
    }
    /**
     * Tells whether the list of this application is open at the moment.
     */
    public function isBrowsing():Boolean
    {
      return fileList != null;
    }
    /**
     * Starts the browsing for a file, the way a click on this button does it: the file
     * picked before is dropped, and the list of this application or the dialog of the
     * operating system is opened.
     */
    public function browse():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile browse> called.", 1);
      destroyFile();
      getBaseEventDispatcher().dispatchEvent(eventFileBrowse);
      if (browseInApplication)
      {
        createFileList();
        return;
      }
      file = new File();
      addFileListeners();
      try
      {
        file.browseForOpen(application.getLabelManager().getLabel(EnumTextKeys.BUTTON_FILE_DIALOG_TITLE()), fileFilters);
      }
      catch (e:Error)
      {
        if (application.isTraced(7)) application.trace("<" + this + " ButtonFile browse> the dialog of the files could not be opened: " + e, 7);
        destroyFile();
      }
    }
    /**
     * Closes the list of this application without a file, when it is open.
     */
    public function closeFileList():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile closeFileList> called.", 1);
      if (fileList == null)
      {
        return;
      }
      if (stage != null)
      {
        stage.removeEventListener(MouseEvent.MOUSE_DOWN, hasToCloseByMouse);
        stage.removeEventListener(KeyboardEvent.KEY_DOWN, hasToCloseByKeyboard);
      }
      // the list is removed on demand here, outside of the destroy of this object
      fileList.destroy();
      if (contains(fileList))
      {
        removeChild(fileList);
      }
      fileList = null;
      setBaseWorkingButtonVisible(true);
      resize();
    }
    /**
     * Uploads the file picked with the given request. The progress is told by the label of
     * this button, and the done or the fail event tells the end of it.
     * @param urlRequest the request of the upload
     */
    public function upload(urlRequest:URLRequest):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile upload> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile upload> urlRequest: " + (urlRequest == null ? null : urlRequest.url), 0);
      if (urlRequest == null || file == null)
      {
        if (application.isTraced(6)) application.trace("<" + this + " ButtonFile upload> there is no request or no file to upload!", 6);
        return;
      }
      try
      {
        file.upload(urlRequest);
      }
      catch (e:Error)
      {
        if (application.isTraced(7)) application.trace("<" + this + " ButtonFile upload> the upload could not be started: " + e, 7);
        uploadFailed("" + e);
      }
    }
    /**
     * Returns the answer of the server after an upload, or the error that upload has
     * ended with.
     */
    public function getUploadCompleteData():String
    {
      return uploadCompleteData;
    }
    /**
     * The label of this button tells the state of the file, so it cannot be set from the
     * outside: this does nothing.
     * @param newLabel the new text or text key of this button
     */
    override public function setLabel(newLabel:String):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile setLabel> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile setLabel> newLabel: " + newLabel, 0);
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile setLabel> do nothing.", 1);
    }
    /**
     * Asks for the permission of the files as soon as this button gets onto the stage: the
     * list of this application reads the directories of the device.
     * @param e the added to stage event
     */
    override protected function addedToStage(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile addedToStage> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile addedToStage> e: " + e, 0);
      super.addedToStage(e);
      application.askForFilePermission();
    }
    /**
     * Closes the list of this application: it listens to the stage while it is open.
     * @param e the removed from stage event
     */
    override protected function removedFromStage(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile removedFromStage> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile removedFromStage> e: " + e, 0);
      closeFileList();
      super.removedFromStage(e);
    }
    /**
     * Returns the width of this button: the one of the list while it is open.
     */
    override protected function getButtonDw():int
    {
      return fileList != null ? fileList.getDw() : super.getButtonDw();
    }
    /**
     * Returns the height of this button: the one of the list while it is open.
     */
    override protected function getButtonDh():int
    {
      return fileList != null ? fileList.getDh() : super.getButtonDh();
    }
    /**
     * Starts the browsing on a click. The button of a text switches itself off for the time
     * of the work of a click, but the browsing is no such work, so it is switched on again.
     */
    override protected function baseWorkingButtonClick():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile baseWorkingButtonClick> called.", 1);
      super.baseWorkingButtonClick();
      setEnabled(true);
      browse();
    }
    /**
     * Takes the http status of an upload. It is only traced here, an extender of this
     * class can do more with it.
     * @param e the http status event of the file
     */
    protected function httpStatusHandler(e:HTTPStatusEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile httpStatusHandler> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile httpStatusHandler> status: " + e.status, 0);
    }
    /**
     * Displays the given text key and the given text after it on the label of this button.
     * @param textKey the text key of the state
     * @param text the text standing after it, the name of the file for example
     */
    private function displayLabel(textKey:String, text:String = ""):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile displayLabel> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile displayLabel> textKey: " + textKey, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile displayLabel> text: " + text, 0);
      labelTextKey = textKey;
      labelText = text;
      const stateText:String = application.getLabelManager().getLabel(labelTextKey);
      textLabel.setLabel(labelText == "" ? stateText : stateText + " " + labelText);
    }
    /**
     * Registers the listeners of the file: the picking, the cancel of it and the upload.
     */
    private function addFileListeners():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile addFileListeners> called.", 1);
      file.addEventListener(Event.SELECT, fileSelected);
      file.addEventListener(Event.CANCEL, fileCancelled);
      file.addEventListener(Event.OPEN, uploadStarted);
      file.addEventListener(ProgressEvent.PROGRESS, uploadProgress);
      file.addEventListener(Event.COMPLETE, uploadCompleted);
      file.addEventListener(DataEvent.UPLOAD_COMPLETE_DATA, uploadDataReceived);
      file.addEventListener(HTTPStatusEvent.HTTP_STATUS, httpStatusHandler);
      file.addEventListener(IOErrorEvent.IO_ERROR, uploadError);
      file.addEventListener(SecurityErrorEvent.SECURITY_ERROR, uploadError);
    }
    /**
     * Cancels everything going on with the file and drops its listeners, when there is one.
     */
    private function removeFileListeners():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile removeFileListeners> called.", 1);
      if (file == null)
      {
        return;
      }
      file.cancel();
      file.removeEventListener(Event.SELECT, fileSelected);
      file.removeEventListener(Event.CANCEL, fileCancelled);
      file.removeEventListener(Event.OPEN, uploadStarted);
      file.removeEventListener(ProgressEvent.PROGRESS, uploadProgress);
      file.removeEventListener(Event.COMPLETE, uploadCompleted);
      file.removeEventListener(DataEvent.UPLOAD_COMPLETE_DATA, uploadDataReceived);
      file.removeEventListener(HTTPStatusEvent.HTTP_STATUS, httpStatusHandler);
      file.removeEventListener(IOErrorEvent.IO_ERROR, uploadError);
      file.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, uploadError);
    }
    /**
     * Opens the list of this application in the start directory, in the place of the button.
     */
    private function createFileList():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile createFileList> called.", 1);
      if (fileList != null)
      {
        return;
      }
      fileList = new ListPanel(application);
      addChild(fileList);
      fileList.setCanBeEmpty(true);
      fileList.setMultiple(false);
      // the names of the files are displayed as they are, brackets and all
      fileList.setTextKeysEnabled(false);
      fileList.setNumOfElements(application.getComponentsConfig().getFileBrowseMaxElements());
      fileList.setDw(getFileListDw());
      fileList.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), fileListChanged);
      fileList.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), fileListResized);
      openDirectory(startDirectory);
      setBaseWorkingButtonVisible(false);
      resize();
      if (stage != null)
      {
        stage.addEventListener(MouseEvent.MOUSE_DOWN, hasToCloseByMouse, false, 0, true);
        stage.addEventListener(KeyboardEvent.KEY_DOWN, hasToCloseByKeyboard, false, 0, true);
      }
    }
    /**
     * Returns the width of the list of the files: the fileBrowseWidthFactor of the
     * ComponentsConfig times the font size in use.
     */
    private function getFileListDw():int
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile getFileListDw> called.", 1);
      return application.getComponentsConfig().getFileBrowseWidthFactor() * application.getFontSizeInUse();
    }
    /**
     * Displays the content of the given directory in the list: the parent directory first,
     * then the directories and then the files the filters offer.
     * @param directory the directory to be displayed
     */
    private function openDirectory(directory:File):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile openDirectory> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile openDirectory> directory: " + directory.nativePath, 0);
      const labels:Array = new Array();
      const files:Array = new Array();
      const icons:Array = new Array();
      if (directory.parent != null)
      {
        labels.push("..");
        files.push(directory.parent);
        icons.push(EnumIcons.leftarrow());
      }
      var listing:Array = new Array();
      try
      {
        listing = directory.getDirectoryListing().sort(compareFiles);
      }
      catch (e:Error)
      {
        if (application.isTraced(7)) application.trace("<" + this + " ButtonFile openDirectory> the directory could not be read: " + e, 7);
      }
      var entry:File = null;
      for (var i:int = 0; i < listing.length; i++)
      {
        entry = File(listing[i]);
        if (entry.isDirectory || fileHasGoodExtension(entry.name))
        {
          labels.push(entry.name);
          files.push(entry);
          icons.push(entry.isDirectory ? EnumIcons.folder() : EnumIcons.file());
        }
      }
      fileList.setArrays(labels, files, icons);
    }
    /**
     * Tells whether the given name of a file has an extension one of the filters offers.
     * @param fileName the name of the file
     */
    private function fileHasGoodExtension(fileName:String):Boolean
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile fileHasGoodExtension> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile fileHasGoodExtension> fileName: " + fileName, 0);
      const extensionPoint:int = fileName.lastIndexOf(".");
      const extension:String = fileName.substr(extensionPoint + 1).toLowerCase();
      var filterExtensions:String = "";
      for (var i:int = 0; i < fileFilters.length; i++)
      {
        filterExtensions = FileFilter(fileFilters[i]).extension.toLowerCase() + ";";
        if (filterExtensions.indexOf(".*") != -1)
        {
          return true;
        }
        if (extensionPoint > 0 && filterExtensions.indexOf("." + extension + ";") != -1)
        {
          return true;
        }
      }
      return false;
    }
    /**
     * Orders the entries of a directory: the directories first, then the files, both by
     * their names.
     * @param file1 the first entry
     * @param file2 the second entry
     * @return a negative number when the first entry stands first, a positive one otherwise
     */
    private function compareFiles(file1:File, file2:File):int
    {
      if (file1.isDirectory != file2.isDirectory)
      {
        return file1.isDirectory ? -1 : 1;
      }
      return file1.name.toLowerCase().localeCompare(file2.name.toLowerCase());
    }
    /**
     * Displays the name of the file picked and tells the change of it. A file of a name the
     * regular expression of the names does not let through is dropped.
     * @param e the select event of the file, null when it is called by this class
     */
    private function fileSelected(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile fileSelected> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile fileSelected> e: " + e, 0);
      if (file == null || !fileNameRegExp.test(file.name))
      {
        if (application.isTraced(6)) application.trace("<" + this + " ButtonFile fileSelected> the name of this file is not accepted!", 6);
        destroyFile();
        return;
      }
      displayLabel(EnumTextKeys.BUTTON_FILE_SELECTED(), file.name);
      getBaseEventDispatcher().dispatchEvent(eventChanged);
    }
    /**
     * The dialog of the operating system has been closed without a file.
     * @param e the cancel event of the file
     */
    private function fileCancelled(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile fileCancelled> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile fileCancelled> e: " + e, 0);
      destroyFile();
      getBaseEventDispatcher().dispatchEvent(eventFileBrowseCancel);
    }
    /**
     * Switches this button off for the time of the upload that has just started.
     * @param e the open event of the file
     */
    private function uploadStarted(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile uploadStarted> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile uploadStarted> e: " + e, 0);
      setEnabled(false);
    }
    /**
     * Displays the progress of the upload in percents.
     * @param e the progress event of the file
     */
    private function uploadProgress(e:ProgressEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile uploadProgress> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile uploadProgress> e: " + e, 0);
      const percent:int = e.bytesTotal > 0 ? Math.ceil(e.bytesLoaded / e.bytesTotal * 100) : 0;
      displayLabel(EnumTextKeys.BUTTON_FILE_UPLOADING(), percent + "%");
    }
    /**
     * Displays the end of the upload and switches this button on again.
     * @param e the complete event of the file
     */
    private function uploadCompleted(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile uploadCompleted> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile uploadCompleted> e: " + e, 0);
      displayLabel(EnumTextKeys.BUTTON_FILE_UPLOADED(), file.name);
      setEnabled(true);
    }
    /**
     * Keeps the answer of the server and tells that the upload is done.
     * @param e the upload complete data event of the file
     */
    private function uploadDataReceived(e:DataEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile uploadDataReceived> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile uploadDataReceived> e: " + e, 0);
      uploadCompleteData = e.data;
      getBaseEventDispatcher().dispatchEvent(eventFileUploadDone);
    }
    /**
     * Takes the io or the security error of the upload.
     * @param e the error event of the file
     */
    private function uploadError(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile uploadError> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile uploadError> e: " + e, 0);
      uploadFailed("" + e);
    }
    /**
     * Keeps the error the upload has ended with, switches this button on again and tells
     * that the upload has failed.
     * @param error the text of the error
     */
    private function uploadFailed(error:String):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile uploadFailed> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile uploadFailed> error: " + error, 0);
      uploadCompleteData = error;
      setEnabled(true);
      getBaseEventDispatcher().dispatchEvent(eventFileUploadFail);
    }
    /**
     * Opens the directory picked in the list, or picks the file picked there and closes
     * the list.
     * @param e the changed event of the list
     */
    private function fileListChanged(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile fileListChanged> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile fileListChanged> e: " + e, 0);
      const index:int = int(fileList.getSelectedIndexes()[0]);
      if (index < 0)
      {
        return;
      }
      const picked:File = File(fileList.getArrayValues()[index]);
      if (picked.isDirectory)
      {
        openDirectory(picked);
        return;
      }
      closeFileList();
      setFile(picked);
    }
    /**
     * Takes the size of the list while it is open.
     * @param e the dimensions changed event of the list
     */
    private function fileListResized(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile fileListResized> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile fileListResized> e: " + e, 0);
      resize();
    }
    /**
     * Displays the state of the label again in the new language: the label resolves no text
     * key by itself, see the constructor.
     * @param e the lang changed event of the application
     */
    private function langChanged(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile langChanged> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile langChanged> e: " + e, 0);
      displayLabel(labelTextKey, labelText);
    }
    /**
     * Gives the open list the width belonging to the new font size of the application.
     * @param e the font size changed event of the application
     */
    private function fontSizeChanged(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile fontSizeChanged> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile fontSizeChanged> e: " + e, 0);
      if (fileList != null)
      {
        fileList.setDw(getFileListDw());
      }
    }
    /**
     * Closes the list when the mouse has been pressed outside of it.
     * @param e the mouse down event of the stage
     */
    private function hasToCloseByMouse(e:MouseEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile hasToCloseByMouse> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile hasToCloseByMouse> e: " + e, 0);
      if (fileList != null && !(mouseX >= fileList.getCx() && mouseX <= fileList.getCx(true)
        && mouseY >= fileList.getCy() && mouseY <= fileList.getCy(true)))
      {
        closeFileList();
      }
    }
    /**
     * Closes the list on the tab and on the escape key.
     * @param e the key down event of the stage
     */
    private function hasToCloseByKeyboard(e:KeyboardEvent):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile hasToCloseByKeyboard> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile hasToCloseByKeyboard> e: " + e, 0);
      if (e.keyCode == Keyboard.TAB || e.keyCode == Keyboard.ESCAPE)
      {
        closeFileList();
      }
    }
    /**
     * Destroys this object and frees up everything.
     */
    override public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ButtonFile destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile destroy> 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher().", 0);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_FONT_SIZE_CHANGED(), fontSizeChanged);
      application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_LANG_CHANGED(), langChanged);
      removeFileListeners();
      if (stage != null)
      {
        stage.removeEventListener(MouseEvent.MOUSE_DOWN, hasToCloseByMouse);
        stage.removeEventListener(KeyboardEvent.KEY_DOWN, hasToCloseByKeyboard);
      }
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile destroy> 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.", 0);
      eventChanged.stopImmediatePropagation();
      eventFileBrowse.stopImmediatePropagation();
      eventFileBrowseCancel.stopImmediatePropagation();
      eventFileUploadDone.stopImmediatePropagation();
      eventFileUploadFail.stopImmediatePropagation();
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile destroy> 3: calling the super destroy.", 0);
      // the step 4 is logged before the super destroy on purpose: that one clears the
      // application reference of this object, so nothing can be traced after it
      if (application.isTraced(0)) application.trace("<" + this + " ButtonFile destroy> 4: every reference and value should be reset to null, 0 or false.", 0);
      super.destroy();
      file = null;
      fileList = null;
      startDirectory = null;
      fileFilters = null;
      browseInApplication = false;
      fileNameRegExp = null;
      labelTextKey = null;
      labelText = null;
      uploadCompleteData = null;
      eventChanged = null;
      eventFileBrowse = null;
      eventFileBrowseCancel = null;
      eventFileUploadDone = null;
      eventFileUploadFail = null;
    }
  }
}
