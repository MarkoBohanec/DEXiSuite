// DexiTools.pas is part of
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
// DexiTools.pas implements platform-dependent DEXi methods.
// ----------

namespace DexiWin;

interface

 uses
  System.IO,
  RemObjects.Elements.RTL,
  DexiUtils,
  DexiLibrary;

type
  OnDataWriteMethod = public block (aIndex, aCount: Integer);

type
  /// <summary>
  /// Save results of DexiSamplingEvaluator to a CSV or tab-delimited file.
  /// Requires writing text files line by line, because of their size, which is platform-dependent.
  /// </summary>
  DexiExpandedDataWriter = public class
  private
    fSamplingEvaluator: DexiSamplingEvaluator;
    fCancelled: Boolean;
    fOnDataWrite: OnDataWriteMethod;
  public
    constructor (aSamplingEvaluator: DexiSamplingEvaluator);
    method SaveToFile(aFileName: String; aValueType: ValueStringType; aAsCsv: Boolean; aInvariant: Boolean := true);
    method SaveToTab(aFileName: String; aValueType: ValueStringType);
    method SaveToCsv(aFileName: String; aValueType: ValueStringType; aInvariant: Boolean := true);
    method Cancel;
    property SamplingEvaluator: DexiSamplingEvaluator read fSamplingEvaluator;
    property OnDataWrite: OnDataWriteMethod read fOnDataWrite write fOnDataWrite;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

{$REGION DexiExpandedDataWriter}

constructor DexiExpandedDataWriter(aSamplingEvaluator: DexiSamplingEvaluator);
begin
  inherited constructor;
  fSamplingEvaluator := aSamplingEvaluator;
end;

method DexiExpandedDataWriter.SaveToFile(aFileName: String; aValueType: ValueStringType; aAsCsv: Boolean; aInvariant: Boolean := true);

  method FieldStr(aStr: String): String;
  begin
    result :=
      if aAsCsv then Utils.QuoteStr(aStr)
      else aStr;
  end;

begin
  fCancelled := false;
  fSamplingEvaluator.Restart;
  var lDelim := if aAsCsv then if aInvariant then ',' else ';' else Utils.TabChar;
  var ss := new DexiScaleStrings;
  ss.ValueType := aValueType;
  var sb := new StringBuilder;
  using fs := new StreamWriter(aFileName, false, Encoding.UTF8) do
    try
      // head
      sb.Append('#');
      sb.Append(lDelim);
      for each lAtt in fSamplingEvaluator.Inputs do
        begin
          sb.Append(FieldStr(lAtt.Name));
          sb.Append(lDelim);
        end;
      sb.Append(FieldStr(fSamplingEvaluator.Root.Name));
      fs.WriteLine(sb.ToString);
      // records
      var lAlt := fSamplingEvaluator.NextEvaluation;
      while (lAlt <> nil) and not fCancelled do
        begin
          sb.Clear;
          if (fSamplingEvaluator.Index mod 10000) = 0 then
            gc.WaitForPendingFinalizers;
          sb.Append(Utils.IntToStr(fSamplingEvaluator.Index));
          sb.Append(lDelim);
          for each lAtt in fSamplingEvaluator.Inputs do
            begin
              sb.Append(FieldStr(ss.ValueOnScaleString(lAlt[lAtt], lAtt.Scale)));
              sb.Append(lDelim);
            end;
          sb.Append(FieldStr(ss.ValueOnScaleString(lAlt[fSamplingEvaluator.Root], fSamplingEvaluator.Root.Scale)));
          fs.WriteLine(sb.ToString);
          if fOnDataWrite <> nil then
            fOnDataWrite(fSamplingEvaluator.Index, fSamplingEvaluator.SampleSize);
          lAlt := fSamplingEvaluator.NextEvaluation;
        end;
    except on E: Exception do
      begin
        File.Delete(aFileName);
        raise;
      end;
    end;
  if fCancelled then
    File.Delete(aFileName);
end;

method DexiExpandedDataWriter.SaveToTab(aFileName: String; aValueType: ValueStringType);
begin
  SaveToFile(aFileName, aValueType, false);
end;

method DexiExpandedDataWriter.SaveToCsv(aFileName: String; aValueType: ValueStringType; aInvariant: Boolean := true);
begin
  SaveToFile(aFileName, aValueType, true, aInvariant);
end;

method DexiExpandedDataWriter.Cancel;
begin
  fCancelled := true;
end;

{$ENDREGION}

end.
