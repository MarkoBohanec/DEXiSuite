// FormExportExpanded.pas is part of
//
// DEXiWin, DEXi Decision Modeling Software
//
// Copyright (C) 2023-2025 Department of Knowledge Technologies, Jožef Stefan Institute
//
// DEXiWin is free software, distributed under terms of the GNU General Public License
// as published by the Free Software Foundation, either version 3 of the License,
// or (at your option) any later version.
//
// ----------
// FormExpertExpanded.pas acquires settings for exporting expanded decision tables
// that correspond to currently selected atribute. Only tabular decision tables are considered.
// Initial settings are propagated from DexModel settings, but are not pushed back.
// ----------

namespace DexiWin;

interface

uses
  System.Drawing,
  System.Collections,
  System.Collections.Generic,
  System.Linq,
  System.Windows.Forms,
  System.ComponentModel,
  RemObjects.Elements.RTL,
  DexiUtils,
  DexiLibrary;

type
  /// <summary>
  /// Summary description for FormExportExpanded.
  /// </summary>
  FormExportExpanded = partial class(System.Windows.Forms.Form)
  private
    method EditSize_ValueChanged(sender: System.Object; e: System.EventArgs);
    method EditPercent_ValueChanged(sender: System.Object; e: System.EventArgs);
    method ChkUnique_CheckedChanged(sender: System.Object; e: System.EventArgs);
    method ChkSample_CheckedChanged(sender: System.Object; e: System.EventArgs);
    fUpdateLevel: Integer;
    fError: String;
    fRoot: DexiAttribute;
    fInputs: DexiAttributeList;
    fSpaceSize: Int64;
    fSamplingSize: Int64;
    fSamplingPercent: Integer;
  protected
    method Dispose(aDisposing: Boolean); override;
  public
    constructor;
    method SetForm(aModel: DexiModel; aAtt: DexiAttribute);
    method CheckForErrors;
    method UpdateForm;
    property Error: Boolean read fError <> nil;
    property Root: DexiAttribute read fRoot;
    property Inputs: DexiAttributeList read fInputs;
    property Sampling: Boolean read ChkSample.Checked;
    property Unique: Boolean read ChkUnique.Checked;
    property SamplingSize: Int64 read fSamplingSize;
    property SampleSize: Int64 read if Sampling then fSamplingSize else fSpaceSize;
    property DataType: ValueStringType read ValueStringType(EditFncValues.SelectedIndex);
    property CsvInvariant: Boolean read EditFncCsvFormat.SelectedIndex = 1;
  end;

implementation

{$REGION Construction and Disposition}
constructor FormExportExpanded;
begin
  //
  // Required for Windows Form Designer support
  //
  InitializeComponent();

  //
  // TODO: Add any constructor code after InitializeComponent call
  //
end;

method FormExportExpanded.Dispose(aDisposing: Boolean);
begin
  if aDisposing then begin
    if assigned(components) then
      components.Dispose();

    //
    // TODO: Add custom disposition code here
    //
  end;
  inherited Dispose(aDisposing);
end;
{$ENDREGION}

method FormExportExpanded.SetForm(aModel: DexiModel; aAtt: DexiAttribute);
begin
  fUpdateLevel := 0;
  inc(fUpdateLevel);
  try
    fRoot := aAtt;
    LblRootAttributeName.Text := aAtt.Name;
    fInputs := aAtt.CollectBasicForExpansion;
    fSpaceSize := DexiAttribute.SpaceSizeOf(fInputs);
    ListInputs.Items.Clear;
    for each lAtt in fInputs do
      begin
        var lScaleText := if lAtt:Scale = nil then DexiString.SDexiUndefined else lAtt.Scale.ScaleText;
        ListInputs.Items.Add(lAtt.Name + ': ' + lScaleText);
      end;
    if fInputs.Count > 0 then
      ListInputs.SelectedIndex := 0;
    TxtAttNumber.Text := Utils.IntToStr(fInputs.Count);
    LblSpaceSize.Text := Convert.ToString(fSpaceSize);
    fSamplingSize := fSpaceSize;
    fSamplingPercent := 100;
    EditSize.Maximum := fSpaceSize;
    ChkSample.Checked := false;
    ChkUnique.Checked := true;
    EditFncValues.SelectedIndex := ord(aModel.Settings.FncDataType);
    EditFncCsvFormat.SelectedIndex := if aModel.Settings.FncCsvInvariant then 1 else 0;
  finally
    dec(fUpdateLevel);
  end;
  UpdateForm;
end;

method FormExportExpanded.CheckForErrors;
begin
  fError := nil;
  if fSpaceSize < 0 then
    fError := "Not all input attributes have discrete scales"
  else if fSpaceSize > DexiSampler.MaxSpaceSize then
    fError := $"Too large space size: {fSpaceSize} > {DexiSampler.MaxSpaceSize}"
  else if SampleSize <= 0 then
    fError := "Nothing to export";
end;

method FormExportExpanded.UpdateForm;
begin
  CheckForErrors;
  inc(fUpdateLevel);
  try
    BtnOK.Enabled := not Error;
    LblError.Text := if Error then fError else '';
    if Sampling then
      begin
        EditPercent.Value := fSamplingPercent;
        EditSize.Value := fSamplingSize;
      end
    else
      begin
        EditPercent.Value := 100;
        EditSize.Value := fSpaceSize;
      end;
    EditPercent.Enabled := Sampling;
    EditSize.Enabled := Sampling;
    ChkUnique.Visible := Sampling;
  finally
    dec(fUpdateLevel);
  end;
end;

method FormExportExpanded.ChkSample_CheckedChanged(sender: System.Object; e: System.EventArgs);
begin
  UpdateForm;
end;

method FormExportExpanded.ChkUnique_CheckedChanged(sender: System.Object; e: System.EventArgs);
begin
  UpdateForm;
end;

method FormExportExpanded.EditPercent_ValueChanged(sender: System.Object; e: System.EventArgs);
begin
  if fUpdateLevel > 0 then
    exit;
  fSamplingPercent := Integer(EditPercent.Value);
  fSamplingSize := Math.Round((fSamplingPercent / 100.0) * fSpaceSize);
  UpdateForm;
end;

method FormExportExpanded.EditSize_ValueChanged(sender: System.Object; e: System.EventArgs);
begin
  if fUpdateLevel > 0 then
    exit;
  fSamplingSize := Int64(EditSize.Value);
  fSamplingPercent := Math.Round((100.0 * fSamplingSize) / fSpaceSize);
  UpdateForm;
end;

end.