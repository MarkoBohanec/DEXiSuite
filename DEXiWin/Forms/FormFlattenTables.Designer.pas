namespace DexiWin;

interface

{$HIDE H7}

uses
  System.Drawing,
  System.Collections,
  System.Windows.Forms,
  System.ComponentModel;

type
  FormFlattenTables = public partial class
  {$REGION Windows Form Designer generated fields}
  private
    LblError: System.Windows.Forms.Label;
    BtnCancel: System.Windows.Forms.Button;
    BtnOK: System.Windows.Forms.Button;
    LblWarning: System.Windows.Forms.Label;
    ChkInPlace: System.Windows.Forms.CheckBox;
    
    ListInputs: System.Windows.Forms.ListBox;
    TxtAttNumber: System.Windows.Forms.TextBox;
    LblRootAttributeName: System.Windows.Forms.Label;
    LblSpaceSize: System.Windows.Forms.Label;
    
    
    LblSize: System.Windows.Forms.Label;
    LblInpAttributes: System.Windows.Forms.Label;
    LblRootAttribute: System.Windows.Forms.Label;
    
    var components: System.ComponentModel.Container := nil;
    method InitializeComponent;
  {$ENDREGION}
  end;

implementation

{$REGION Windows Form Designer generated code}
method FormFlattenTables.InitializeComponent;
begin
  self.ListInputs := new System.Windows.Forms.ListBox();
  self.TxtAttNumber := new System.Windows.Forms.TextBox();
  self.LblRootAttributeName := new System.Windows.Forms.Label();
  self.LblSpaceSize := new System.Windows.Forms.Label();
  self.LblSize := new System.Windows.Forms.Label();
  self.LblInpAttributes := new System.Windows.Forms.Label();
  self.LblRootAttribute := new System.Windows.Forms.Label();
  self.ChkInPlace := new System.Windows.Forms.CheckBox();
  self.LblError := new System.Windows.Forms.Label();
  self.BtnCancel := new System.Windows.Forms.Button();
  self.BtnOK := new System.Windows.Forms.Button();
  self.LblWarning := new System.Windows.Forms.Label();
  self.SuspendLayout();
  self.ListInputs.FormattingEnabled := true;
  self.ListInputs.Location := new System.Drawing.Point(122, 48);
  self.ListInputs.Name := 'ListInputs';
  self.ListInputs.Size := new System.Drawing.Size(248, 95);
  self.ListInputs.TabIndex := 120;
  self.TxtAttNumber.BorderStyle := System.Windows.Forms.BorderStyle.None;
  self.TxtAttNumber.Location := new System.Drawing.Point(385, 48);
  self.TxtAttNumber.Name := 'TxtAttNumber';
  self.TxtAttNumber.ReadOnly := true;
  self.TxtAttNumber.Size := new System.Drawing.Size(57, 13);
  self.TxtAttNumber.TabIndex := 119;
  self.TxtAttNumber.Text := '#attributes';
  self.LblRootAttributeName.AutoSize := true;
  self.LblRootAttributeName.Font := new System.Drawing.Font('Microsoft Sans Serif', 8.25, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, (238 as System.Byte));
  self.LblRootAttributeName.Location := new System.Drawing.Point(120, 18);
  self.LblRootAttributeName.Name := 'LblRootAttributeName';
  self.LblRootAttributeName.Size := new System.Drawing.Size(39, 13);
  self.LblRootAttributeName.TabIndex := 118;
  self.LblRootAttributeName.Text := 'Name';
  self.LblSpaceSize.AutoSize := true;
  self.LblSpaceSize.Location := new System.Drawing.Point(117, 155);
  self.LblSpaceSize.Name := 'LblSpaceSize';
  self.LblSpaceSize.Size := new System.Drawing.Size(27, 13);
  self.LblSpaceSize.TabIndex := 117;
  self.LblSpaceSize.Text := 'Size';
  self.LblSize.AutoSize := true;
  self.LblSize.Location := new System.Drawing.Point(12, 155);
  self.LblSize.Name := 'LblSize';
  self.LblSize.Size := new System.Drawing.Size(101, 13);
  self.LblSize.TabIndex := 114;
  self.LblSize.Text := 'Decision space size';
  self.LblInpAttributes.AutoSize := true;
  self.LblInpAttributes.Location := new System.Drawing.Point(12, 48);
  self.LblInpAttributes.Name := 'LblInpAttributes';
  self.LblInpAttributes.Size := new System.Drawing.Size(80, 13);
  self.LblInpAttributes.TabIndex := 113;
  self.LblInpAttributes.Text := 'Input attributes:';
  self.LblRootAttribute.AutoSize := true;
  self.LblRootAttribute.Location := new System.Drawing.Point(12, 18);
  self.LblRootAttribute.Name := 'LblRootAttribute';
  self.LblRootAttribute.Size := new System.Drawing.Size(96, 13);
  self.LblRootAttribute.TabIndex := 112;
  self.LblRootAttribute.Text := 'Flattening tables of';
  self.ChkInPlace.AutoSize := true;
  self.ChkInPlace.Location := new System.Drawing.Point(15, 180);
  self.ChkInPlace.Name := 'ChkInPlace';
  self.ChkInPlace.Size := new System.Drawing.Size(129, 17);
  self.ChkInPlace.TabIndex := 122;
  self.ChkInPlace.Text := 'Flatten tables in-place';
  self.ChkInPlace.UseVisualStyleBackColor := true;
  self.LblError.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.LblError.AutoSize := true;
  self.LblError.ForeColor := System.Drawing.Color.Red;
  self.LblError.Location := new System.Drawing.Point(184, 214);
  self.LblError.Name := 'LblError';
  self.LblError.Size := new System.Drawing.Size(29, 13);
  self.LblError.TabIndex := 125;
  self.LblError.Text := 'Error';
  self.BtnCancel.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnCancel.CausesValidation := false;
  self.BtnCancel.DialogResult := System.Windows.Forms.DialogResult.Cancel;
  self.BtnCancel.Location := new System.Drawing.Point(96, 209);
  self.BtnCancel.Name := 'BtnCancel';
  self.BtnCancel.Size := new System.Drawing.Size(75, 23);
  self.BtnCancel.TabIndex := 124;
  self.BtnCancel.Text := '&Cancel';
  self.BtnCancel.UseVisualStyleBackColor := true;
  self.BtnOK.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnOK.DialogResult := System.Windows.Forms.DialogResult.OK;
  self.BtnOK.Location := new System.Drawing.Point(15, 209);
  self.BtnOK.Name := 'BtnOK';
  self.BtnOK.Size := new System.Drawing.Size(75, 23);
  self.BtnOK.TabIndex := 123;
  self.BtnOK.Text := '&Flatten';
  self.BtnOK.UseVisualStyleBackColor := true;
  self.LblWarning.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.LblWarning.AutoSize := true;
  self.LblWarning.ForeColor := System.Drawing.Color.Purple;
  self.LblWarning.Location := new System.Drawing.Point(184, 214);
  self.LblWarning.Name := 'LblWarning';
  self.LblWarning.Size := new System.Drawing.Size(47, 13);
  self.LblWarning.TabIndex := 126;
  self.LblWarning.Text := 'Warning';
  self.AutoScaleDimensions := new System.Drawing.SizeF(6.0, 13.0);
  self.AutoScaleMode := System.Windows.Forms.AutoScaleMode.Font;
  self.ClientSize := new System.Drawing.Size(456, 244);
  self.Controls.Add(self.LblWarning);
  self.Controls.Add(self.LblError);
  self.Controls.Add(self.BtnCancel);
  self.Controls.Add(self.BtnOK);
  self.Controls.Add(self.ChkInPlace);
  self.Controls.Add(self.ListInputs);
  self.Controls.Add(self.TxtAttNumber);
  self.Controls.Add(self.LblRootAttributeName);
  self.Controls.Add(self.LblSpaceSize);
  self.Controls.Add(self.LblSize);
  self.Controls.Add(self.LblInpAttributes);
  self.Controls.Add(self.LblRootAttribute);
  self.Name := 'FormFlattenTables';
  self.StartPosition := System.Windows.Forms.FormStartPosition.CenterParent;
  self.Text := 'Flatten (Join) Subordinate Decision Tables';
  self.ResumeLayout(false);
  self.PerformLayout();
end;
{$ENDREGION}

end.