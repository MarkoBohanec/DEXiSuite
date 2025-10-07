// FormSearch.pas is part of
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
// FormRunner.pas implements running a method while showing a progress bar.
// Supports cancelling the process.
// ----------

namespace DexiWin;

interface

uses
  System.Drawing,
  System.Collections,
  System.Collections.Generic,
  System.Linq,
  System.Windows.Forms,
  System.ComponentModel;

type
  /// <summary>
  /// Summary description for FormRunner.
  /// </summary>
  FormRunner = public partial class(System.Windows.Forms.Form)
  private
    method BtnCancel_Click(sender: System.Object; e: System.EventArgs);
    method FormRunner_Shown(sender: System.Object; e: System.EventArgs);
    fCancelled := false;
    fOnRun: OnRunnerRun;
  protected
    method Dispose(aDisposing: Boolean); override;
  public
    constructor;
    property Message: String read LblMessage.Text write LblMessage.Text;
    property Percentage: Integer read BarProgress.Value write BarProgress.Value;
    property Cancelled: Boolean read fCancelled write fCancelled;
    property OnRun: OnRunnerRun read fOnRun write fOnRun;
  end;

type
  OnRunnerRun = public block;

implementation

{$REGION Construction and Disposition}
constructor FormRunner;
begin
  //
  // Required for Windows Form Designer support
  //
  InitializeComponent();

  //
  // TODO: Add any constructor code after InitializeComponent call
  //
end;

method FormRunner.Dispose(aDisposing: Boolean);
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

method FormRunner.FormRunner_Shown(sender: System.Object; e: System.EventArgs);
begin
  if assigned(OnRun) then
    OnRun();
  BtnClose.Visible := true;
  BtnCancel.Visible := false;
end;

method FormRunner.BtnCancel_Click(sender: System.Object; e: System.EventArgs);
begin
  fCancelled := true;
end;

end.