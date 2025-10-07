// FormDecomposeTables.pas is part of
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
// FormDecomposeTables.pas is a GUI dialogue for preparing and parameterizing decomposing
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
  RemObjects.Elements.RTL,
  BrightIdeasSoftware,
  DexiUtils,
  DexiLibrary;

type
  /// <summary>
  /// Summary description for FormDecomposeTables.
  /// </summary>
  FormDecomposeTables = partial class(System.Windows.Forms.Form)
  private
    method ViewDecompositions_Click(sender: System.Object; e: System.EventArgs);
    fModel: DexiModel;
    fRoot: DexiAttribute;
    fFunct: DexiTabularFunction;
    fDecompositions: List<DecompositionObject>;
  protected
    method Dispose(aDisposing: Boolean); override;
    method GetArgData: String;
    method GetSelectedDecomposition: DecompositionObject;
  public
    constructor;
    method SetForm(aModel: DexiModel; aAtt: DexiAttribute);
    method UpdateForm;
    property Root: DexiAttribute read fRoot;
    property Funct: DexiTabularFunction read fFunct;
    property SelectedDecomposition: DecompositionObject read GetSelectedDecomposition;
  end;

type
  DecompositionObject = public class
  public
    property Number: Integer;
    property Checked: Boolean;
    property Index1: Integer;
    property Index2: Integer;
    property AttName1: String;
    property AttName2: String;
    property Classes: Integer;
    property Decomposer: DexMatrixDecomposer;
  end;

implementation

{$REGION Construction and Disposition}
constructor FormDecomposeTables;
begin
  //
  // Required for Windows Form Designer support
  //
  InitializeComponent();

  //
  // TODO: Add any constructor code after InitializeComponent call
  //
  ViewDecompositions.FullRowSelect := true;
  ViewDecompositions.SelectedBackColor := AppSettings.SelectedColor;
  ViewDecompositions.SelectedForeColor := ViewDecompositions.ForeColor;

  ViewDecompositions.BooleanCheckStatePutter :=
    method(x: Object; chk: Boolean)
    begin
      if (x is DecompositionObject) then
        begin
          var lChecked := DecompositionObject(x).Checked;
          for each lObj in fDecompositions do
            lObj.Checked := false;
          DecompositionObject(x).Checked := not lChecked;
          UpdateForm;
        end;
    end;
end;

method FormDecomposeTables.Dispose(aDisposing: Boolean);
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

method FormDecomposeTables.GetArgData: String;
begin
  var sb := new StringBuilder;
  for i := 0 to fRoot.InpCount - 1 do
    begin
      if i > 0 then sb.Append(', ');
      sb.Append(fRoot.Inputs[i].Name);
      sb.Append(' [');
      sb.Append(Utils.IntToStr(fRoot.Inputs[i].Scale.Count));
      sb.Append(']');
    end;
  result := sb.ToString;
end;

method FormDecomposeTables.GetSelectedDecomposition: DecompositionObject;
begin
  result := nil;
  for each lDecomposition in fDecompositions do
    if lDecomposition.Checked then
      exit lDecomposition;
end;

method FormDecomposeTables.SetForm(aModel: DexiModel; aAtt: DexiAttribute);
begin
  fModel := aModel;
  fRoot := aAtt;
  fFunct := fRoot.Funct as DexiTabularFunction;
  LblRootAttributeName.Text := aAtt.Name;
  LblArgData.Text := GetArgData;
  LblSizeData.Text := Utils.IntToStr(fFunct.Count);
  fDecompositions := new List<DecompositionObject>;
  var lIndex := 0;
  for i := 0 to aAtt.InpCount - 2 do
    for j := i + 1 to aAtt.InpCount - 1 do
      begin
        var lObject := new DecompositionObject(
          Number := lIndex + 1,
          Checked := false,
          Index1 := i,
          Index2 := j,
          AttName1 := aAtt.Inputs[i].Name,
          AttName2 := aAtt.Inputs[j].Name
        );
        var lDecomposer := new DexMatrixDecomposer(fFunct, i, j);
        lObject.Decomposer := lDecomposer;
        lObject.Classes := lDecomposer.Count;
        fDecompositions.Add(lObject);
        inc(lIndex);
      end;
  ViewDecompositions.SetObjects(fDecompositions);
  UpdateForm;
end;

method FormDecomposeTables.UpdateForm;
begin
  if fModel = nil then
    exit;
  var lCheckedCount := 0;
  for i := 0 to fDecompositions.Count - 1 do
    if fDecompositions[i].Checked then
      inc(lCheckedCount);
  BtnOK.Enabled := lCheckedCount = 1;
end;

method FormDecomposeTables.ViewDecompositions_Click(sender: System.Object; e: System.EventArgs);
begin
  UpdateForm;
end;

end.