namespace DexiWin;

interface

{$HIDE H7}

uses
  System.Drawing,
  System.Collections,
  System.Windows.Forms,
  System.ComponentModel;

type
  FormExportExpanded = partial class
  {$REGION Windows Form Designer generated fields}
  private
    LblError: System.Windows.Forms.Label;
    EditSize: System.Windows.Forms.NumericUpDown;
    ListInputs: System.Windows.Forms.ListBox;
    LblSize: System.Windows.Forms.Label;
    GrpSampling: System.Windows.Forms.GroupBox;
    LblExpNumber: System.Windows.Forms.Label;
    LblExpPercent: System.Windows.Forms.Label;
    ChkSample: System.Windows.Forms.CheckBox;
    ChkUnique: System.Windows.Forms.CheckBox;
    EditPercent: System.Windows.Forms.NumericUpDown;
    LblSpaceSize: System.Windows.Forms.Label;
    TxtAttNumber: System.Windows.Forms.TextBox;
    LblInpAttributes: System.Windows.Forms.Label;
    
    LblRootAttributeName: System.Windows.Forms.Label;
    
    
    
    
    
    
    
    
    GrpFncData: System.Windows.Forms.GroupBox;
    
    EditFncCsvFormat: System.Windows.Forms.ComboBox;
    LblFncCsvFormat: System.Windows.Forms.Label;
    
    
    LblFncValues: System.Windows.Forms.Label;
    EditFncValues: System.Windows.Forms.ComboBox;
    BtnCancel: System.Windows.Forms.Button;
    BtnOK: System.Windows.Forms.Button;
    
    
    
    
    
    
    
    
    
    
    
    LblRootAttribute: System.Windows.Forms.Label;
    
    var components: System.ComponentModel.Container := nil;
    method InitializeComponent;
  {$ENDREGION}
  end;

implementation

{$REGION Windows Form Designer generated code}
method FormExportExpanded.InitializeComponent;
begin
  self.LblRootAttribute := new System.Windows.Forms.Label();
  self.LblInpAttributes := new System.Windows.Forms.Label();
  self.LblSize := new System.Windows.Forms.Label();
  self.GrpSampling := new System.Windows.Forms.GroupBox();
  self.LblExpNumber := new System.Windows.Forms.Label();
  self.LblExpPercent := new System.Windows.Forms.Label();
  self.ChkSample := new System.Windows.Forms.CheckBox();
  self.ChkUnique := new System.Windows.Forms.CheckBox();
  self.EditPercent := new System.Windows.Forms.NumericUpDown();
  self.EditSize := new System.Windows.Forms.NumericUpDown();
  self.BtnCancel := new System.Windows.Forms.Button();
  self.BtnOK := new System.Windows.Forms.Button();
  self.GrpFncData := new System.Windows.Forms.GroupBox();
  self.EditFncCsvFormat := new System.Windows.Forms.ComboBox();
  self.LblFncCsvFormat := new System.Windows.Forms.Label();
  self.LblFncValues := new System.Windows.Forms.Label();
  self.EditFncValues := new System.Windows.Forms.ComboBox();
  self.LblSpaceSize := new System.Windows.Forms.Label();
  self.LblRootAttributeName := new System.Windows.Forms.Label();
  self.TxtAttNumber := new System.Windows.Forms.TextBox();
  self.ListInputs := new System.Windows.Forms.ListBox();
  self.LblError := new System.Windows.Forms.Label();
  self.GrpSampling.SuspendLayout();
  (self.EditPercent as System.ComponentModel.ISupportInitialize).BeginInit();
  (self.EditSize as System.ComponentModel.ISupportInitialize).BeginInit();
  self.GrpFncData.SuspendLayout();
  self.SuspendLayout();
  self.LblRootAttribute.AutoSize := true;
  self.LblRootAttribute.Location := new System.Drawing.Point(12, 16);
  self.LblRootAttribute.Name := 'LblRootAttribute';
  self.LblRootAttribute.Size := new System.Drawing.Size(100, 13);
  self.LblRootAttribute.TabIndex := 3;
  self.LblRootAttribute.Text := 'Expanding tables of';
  self.LblInpAttributes.AutoSize := true;
  self.LblInpAttributes.Location := new System.Drawing.Point(12, 46);
  self.LblInpAttributes.Name := 'LblInpAttributes';
  self.LblInpAttributes.Size := new System.Drawing.Size(80, 13);
  self.LblInpAttributes.TabIndex := 5;
  self.LblInpAttributes.Text := 'Input attributes:';
  self.LblSize.AutoSize := true;
  self.LblSize.Location := new System.Drawing.Point(12, 153);
  self.LblSize.Name := 'LblSize';
  self.LblSize.Size := new System.Drawing.Size(101, 13);
  self.LblSize.TabIndex := 7;
  self.LblSize.Text := 'Decision space size';
  self.GrpSampling.Controls.Add(self.LblExpNumber);
  self.GrpSampling.Controls.Add(self.LblExpPercent);
  self.GrpSampling.Controls.Add(self.ChkSample);
  self.GrpSampling.Controls.Add(self.ChkUnique);
  self.GrpSampling.Controls.Add(self.EditPercent);
  self.GrpSampling.Controls.Add(self.EditSize);
  self.GrpSampling.Location := new System.Drawing.Point(8, 182);
  self.GrpSampling.Name := 'GrpSampling';
  self.GrpSampling.Size := new System.Drawing.Size(434, 66);
  self.GrpSampling.TabIndex := 9;
  self.GrpSampling.TabStop := false;
  self.GrpSampling.Text := 'Sampling';
  self.LblExpNumber.AutoSize := true;
  self.LblExpNumber.Location := new System.Drawing.Point(182, 16);
  self.LblExpNumber.Name := 'LblExpNumber';
  self.LblExpNumber.Size := new System.Drawing.Size(63, 13);
  self.LblExpNumber.TabIndex := 7;
  self.LblExpNumber.Text := 'Sample size';
  self.LblExpPercent.AutoSize := true;
  self.LblExpPercent.Location := new System.Drawing.Point(136, 16);
  self.LblExpPercent.Name := 'LblExpPercent';
  self.LblExpPercent.Size := new System.Drawing.Size(15, 13);
  self.LblExpPercent.TabIndex := 6;
  self.LblExpPercent.Text := '%';
  self.ChkSample.AutoSize := true;
  self.ChkSample.Location := new System.Drawing.Point(12, 38);
  self.ChkSample.Name := 'ChkSample';
  self.ChkSample.Size := new System.Drawing.Size(85, 17);
  self.ChkSample.TabIndex := 5;
  self.ChkSample.Text := '&Sample data';
  self.ChkSample.UseVisualStyleBackColor := true;
  self.ChkSample.CheckedChanged += new System.EventHandler(self.ChkSample_CheckedChanged);
  self.ChkUnique.AutoSize := true;
  self.ChkUnique.Location := new System.Drawing.Point(285, 38);
  self.ChkUnique.Name := 'ChkUnique';
  self.ChkUnique.Size := new System.Drawing.Size(127, 17);
  self.ChkUnique.TabIndex := 4;
  self.ChkUnique.Text := 'Make distinct records';
  self.ChkUnique.UseVisualStyleBackColor := true;
  self.ChkUnique.CheckedChanged += new System.EventHandler(self.ChkUnique_CheckedChanged);
  self.EditPercent.Location := new System.Drawing.Point(115, 35);
  self.EditPercent.Name := 'EditPercent';
  self.EditPercent.Size := new System.Drawing.Size(53, 20);
  self.EditPercent.TabIndex := 3;
  self.EditPercent.TextAlign := System.Windows.Forms.HorizontalAlignment.Right;
  self.EditPercent.Value := new System.Decimal(array of System.Int32([1, 0, 0, 0]));
  self.EditPercent.ValueChanged += new System.EventHandler(self.EditPercent_ValueChanged);
  self.EditSize.Location := new System.Drawing.Point(183, 35);
  self.EditSize.Name := 'EditSize';
  self.EditSize.Size := new System.Drawing.Size(79, 20);
  self.EditSize.TabIndex := 2;
  self.EditSize.TextAlign := System.Windows.Forms.HorizontalAlignment.Right;
  self.EditSize.Value := new System.Decimal(array of System.Int32([1, 0, 0, 0]));
  self.EditSize.ValueChanged += new System.EventHandler(self.EditSize_ValueChanged);
  self.BtnCancel.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnCancel.CausesValidation := false;
  self.BtnCancel.DialogResult := System.Windows.Forms.DialogResult.Cancel;
  self.BtnCancel.Location := new System.Drawing.Point(96, 352);
  self.BtnCancel.Name := 'BtnCancel';
  self.BtnCancel.Size := new System.Drawing.Size(75, 23);
  self.BtnCancel.TabIndex := 103;
  self.BtnCancel.Text := '&Cancel';
  self.BtnCancel.UseVisualStyleBackColor := true;
  self.BtnOK.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnOK.DialogResult := System.Windows.Forms.DialogResult.OK;
  self.BtnOK.Location := new System.Drawing.Point(15, 352);
  self.BtnOK.Name := 'BtnOK';
  self.BtnOK.Size := new System.Drawing.Size(75, 23);
  self.BtnOK.TabIndex := 102;
  self.BtnOK.Text := 'E&xport';
  self.BtnOK.UseVisualStyleBackColor := true;
  self.GrpFncData.Controls.Add(self.EditFncCsvFormat);
  self.GrpFncData.Controls.Add(self.LblFncCsvFormat);
  self.GrpFncData.Controls.Add(self.LblFncValues);
  self.GrpFncData.Controls.Add(self.EditFncValues);
  self.GrpFncData.Location := new System.Drawing.Point(8, 254);
  self.GrpFncData.Name := 'GrpFncData';
  self.GrpFncData.Size := new System.Drawing.Size(434, 89);
  self.GrpFncData.TabIndex := 104;
  self.GrpFncData.TabStop := false;
  self.GrpFncData.Text := 'Data format';
  self.EditFncCsvFormat.DropDownStyle := System.Windows.Forms.ComboBoxStyle.DropDownList;
  self.EditFncCsvFormat.FormattingEnabled := true;
  self.EditFncCsvFormat.Items.AddRange(array of System.Object(['Local', 'Invariant']));
  self.EditFncCsvFormat.Location := new System.Drawing.Point(112, 55);
  self.EditFncCsvFormat.Name := 'EditFncCsvFormat';
  self.EditFncCsvFormat.Size := new System.Drawing.Size(150, 21);
  self.EditFncCsvFormat.TabIndex := 34;
  self.LblFncCsvFormat.AutoSize := true;
  self.LblFncCsvFormat.Location := new System.Drawing.Point(10, 58);
  self.LblFncCsvFormat.Name := 'LblFncCsvFormat';
  self.LblFncCsvFormat.Size := new System.Drawing.Size(60, 13);
  self.LblFncCsvFormat.TabIndex := 33;
  self.LblFncCsvFormat.Text := 'CSV format';
  self.LblFncValues.AutoSize := true;
  self.LblFncValues.Location := new System.Drawing.Point(10, 28);
  self.LblFncValues.Name := 'LblFncValues';
  self.LblFncValues.Size := new System.Drawing.Size(39, 13);
  self.LblFncValues.TabIndex := 25;
  self.LblFncValues.Text := 'Val&ues';
  self.EditFncValues.DropDownStyle := System.Windows.Forms.ComboBoxStyle.DropDownList;
  self.EditFncValues.FormattingEnabled := true;
  self.EditFncValues.Items.AddRange(array of System.Object(['Base 0', 'Base 1', 'Text']));
  self.EditFncValues.Location := new System.Drawing.Point(112, 25);
  self.EditFncValues.Name := 'EditFncValues';
  self.EditFncValues.Size := new System.Drawing.Size(150, 21);
  self.EditFncValues.TabIndex := 26;
  self.LblSpaceSize.AutoSize := true;
  self.LblSpaceSize.Location := new System.Drawing.Point(117, 153);
  self.LblSpaceSize.Name := 'LblSpaceSize';
  self.LblSpaceSize.Size := new System.Drawing.Size(27, 13);
  self.LblSpaceSize.TabIndex := 107;
  self.LblSpaceSize.Text := 'Size';
  self.LblRootAttributeName.AutoSize := true;
  self.LblRootAttributeName.Font := new System.Drawing.Font('Microsoft Sans Serif', 8.25, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, (238 as System.Byte));
  self.LblRootAttributeName.Location := new System.Drawing.Point(120, 16);
  self.LblRootAttributeName.Name := 'LblRootAttributeName';
  self.LblRootAttributeName.Size := new System.Drawing.Size(39, 13);
  self.LblRootAttributeName.TabIndex := 108;
  self.LblRootAttributeName.Text := 'Name';
  self.TxtAttNumber.BorderStyle := System.Windows.Forms.BorderStyle.None;
  self.TxtAttNumber.Location := new System.Drawing.Point(385, 46);
  self.TxtAttNumber.Name := 'TxtAttNumber';
  self.TxtAttNumber.ReadOnly := true;
  self.TxtAttNumber.Size := new System.Drawing.Size(57, 13);
  self.TxtAttNumber.TabIndex := 109;
  self.TxtAttNumber.Text := '#attributes';
  self.ListInputs.FormattingEnabled := true;
  self.ListInputs.Location := new System.Drawing.Point(122, 46);
  self.ListInputs.Name := 'ListInputs';
  self.ListInputs.Size := new System.Drawing.Size(248, 95);
  self.ListInputs.TabIndex := 110;
  self.LblError.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.LblError.AutoSize := true;
  self.LblError.ForeColor := System.Drawing.Color.Red;
  self.LblError.Location := new System.Drawing.Point(184, 357);
  self.LblError.Name := 'LblError';
  self.LblError.Size := new System.Drawing.Size(29, 13);
  self.LblError.TabIndex := 111;
  self.LblError.Text := 'Error';
  self.AutoScaleDimensions := new System.Drawing.SizeF(6.0, 13.0);
  self.AutoScaleMode := System.Windows.Forms.AutoScaleMode.Font;
  self.ClientSize := new System.Drawing.Size(456, 387);
  self.Controls.Add(self.LblError);
  self.Controls.Add(self.ListInputs);
  self.Controls.Add(self.TxtAttNumber);
  self.Controls.Add(self.LblRootAttributeName);
  self.Controls.Add(self.LblSpaceSize);
  self.Controls.Add(self.GrpFncData);
  self.Controls.Add(self.BtnCancel);
  self.Controls.Add(self.GrpSampling);
  self.Controls.Add(self.BtnOK);
  self.Controls.Add(self.LblSize);
  self.Controls.Add(self.LblInpAttributes);
  self.Controls.Add(self.LblRootAttribute);
  self.Name := 'FormExportExpanded';
  self.StartPosition := System.Windows.Forms.FormStartPosition.CenterParent;
  self.Text := 'Export Expanded Decision Tables';
  self.GrpSampling.ResumeLayout(false);
  self.GrpSampling.PerformLayout();
  (self.EditPercent as System.ComponentModel.ISupportInitialize).EndInit();
  (self.EditSize as System.ComponentModel.ISupportInitialize).EndInit();
  self.GrpFncData.ResumeLayout(false);
  self.GrpFncData.PerformLayout();
  self.ResumeLayout(false);
  self.PerformLayout();
end;
{$ENDREGION}

end.