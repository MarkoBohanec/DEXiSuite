// FormFlattenTables.pas is part of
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
// FormFlattenTables.pas is a GUI dialogue for preparing and parameterizing flattening (joining)
// decision tables.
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
  DexiUtils,
  DexiLibrary;

type
  /// <summary>
  /// Summary description for FormFlattenTables.
  /// </summary>
  FormFlattenTables = public partial class(System.Windows.Forms.Form)
  private
    fUpdateLevel: Integer;
    fError: String;
    fWarning: String;
    fModel: DexiModel;
    fRoot: DexiAttribute;
    fInputs: DexiAttributeList;
    fSpaceSize: Int64;
  protected
    method Dispose(aDisposing: Boolean); override;
  public
    constructor;
    method SetForm(aModel: DexiModel; aAtt: DexiAttribute);
    method CheckForErrors;
    method UpdateForm;
    property Error: Boolean read fError <> nil;
    property Warning: Boolean read fWarning <> nil;
    property Root: DexiAttribute read fRoot;
    property Inputs: DexiAttributeList read fInputs;
    property SpaceSize: Int64 read fSpaceSize;
    property InPlace: Boolean read ChkInPlace.Checked;
  end;

implementation

{$REGION Construction and Disposition}
constructor FormFlattenTables;
begin
  //
  // Required for Windows Form Designer support
  //
  InitializeComponent();

  //
  // TODO: Add any constructor code after InitializeComponent call
  //
end;

method FormFlattenTables.Dispose(aDisposing: Boolean);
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

method FormFlattenTables.SetForm(aModel: DexiModel; aAtt: DexiAttribute);
begin
  fUpdateLevel := 0;
  inc(fUpdateLevel);
  try
    fModel := aModel;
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
  finally
    dec(fUpdateLevel);
  end;
  UpdateForm;
end;

method FormFlattenTables.CheckForErrors;
begin
  fError := nil;
  fWarning := nil;
  if fSpaceSize < 0 then
    fError := "Not all input attributes have discrete scales"
  else if fSpaceSize > DexiTabularFunction.SpaceSizeLimit then
    fError := $"Flattened table would be too large: {fSpaceSize} rules > {DexiTabularFunction.SpaceSizeLimit}"
  else if not fModel.CanFlattenTables(fRoot, InPlace) then
    fError := "Cannot flatten tables"
  else if fSpaceSize > DexiTabularFunction.SpaceSizeWarning then
    fWarning := $"Flattened table would be very large: {fSpaceSize} rules > {DexiTabularFunction.SpaceSizeWarning}";
end;

method FormFlattenTables.UpdateForm;
begin
  CheckForErrors;
  inc(fUpdateLevel);
  try
    BtnOK.Enabled := not Error;
    LblError.Visible := fError <> nil;
    LblError.Text := fError;
    LblWarning.Visible := fWarning <> nil;
    LblWarning.Text := fWarning;
  finally
    dec(fUpdateLevel);
  end;
end;

end.