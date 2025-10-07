namespace DexiWin;

interface

{$HIDE H7}

uses
  System.Drawing,
  System.Collections,
  System.Windows.Forms,
  System.ComponentModel,
  BrightIdeasSoftware;

type
  FormDecomposeTables = public partial class
  {$REGION Windows Form Designer generated fields}
  private
  public
    ColCheck: BrightIdeasSoftware.OLVColumn;
    ColNumber: BrightIdeasSoftware.OLVColumn;
    ColAtt1: BrightIdeasSoftware.OLVColumn;
    ColAtt2: BrightIdeasSoftware.OLVColumn;
    ColClasses: BrightIdeasSoftware.OLVColumn;
    PanelDecompositions: System.Windows.Forms.Panel;
    ViewDecompositions: BrightIdeasSoftware.ObjectListView;
    LblArguments: System.Windows.Forms.Label;
    LblSize: System.Windows.Forms.Label;
    LblArgData: System.Windows.Forms.Label;
    LblSizeData: System.Windows.Forms.Label;
    LblDecompositions: System.Windows.Forms.Label;
    
    
    BtnCancel: System.Windows.Forms.Button;
    BtnOK: System.Windows.Forms.Button;
    
    
    LblRootAttributeName: System.Windows.Forms.Label;
    
    LblRootAttribute: System.Windows.Forms.Label;
    
    var components: System.ComponentModel.Container := nil;
    method InitializeComponent;
  {$ENDREGION}
  end;

implementation

{$REGION Windows Form Designer generated code}
method FormDecomposeTables.InitializeComponent;
begin
  self.BtnCancel := new System.Windows.Forms.Button();
  self.BtnOK := new System.Windows.Forms.Button();
  self.LblRootAttributeName := new System.Windows.Forms.Label();
  self.LblDecompositions := new System.Windows.Forms.Label();
  self.LblRootAttribute := new System.Windows.Forms.Label();
  self.LblArguments := new System.Windows.Forms.Label();
  self.LblSize := new System.Windows.Forms.Label();
  self.LblArgData := new System.Windows.Forms.Label();
  self.LblSizeData := new System.Windows.Forms.Label();
  self.PanelDecompositions := new System.Windows.Forms.Panel();
  self.ViewDecompositions := new BrightIdeasSoftware.ObjectListView();
  self.ColCheck := (new BrightIdeasSoftware.OLVColumn() as BrightIdeasSoftware.OLVColumn);
  self.ColNumber := (new BrightIdeasSoftware.OLVColumn() as BrightIdeasSoftware.OLVColumn);
  self.ColAtt1 := (new BrightIdeasSoftware.OLVColumn() as BrightIdeasSoftware.OLVColumn);
  self.ColAtt2 := (new BrightIdeasSoftware.OLVColumn() as BrightIdeasSoftware.OLVColumn);
  self.ColClasses := (new BrightIdeasSoftware.OLVColumn() as BrightIdeasSoftware.OLVColumn);
  self.PanelDecompositions.SuspendLayout();
  (self.ViewDecompositions as System.ComponentModel.ISupportInitialize).BeginInit();
  self.SuspendLayout();
  self.BtnCancel.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnCancel.CausesValidation := false;
  self.BtnCancel.DialogResult := System.Windows.Forms.DialogResult.Cancel;
  self.BtnCancel.Location := new System.Drawing.Point(95, 266);
  self.BtnCancel.Name := 'BtnCancel';
  self.BtnCancel.Size := new System.Drawing.Size(75, 23);
  self.BtnCancel.TabIndex := 20;
  self.BtnCancel.Text := '&Cancel';
  self.BtnCancel.UseVisualStyleBackColor := true;
  self.BtnOK.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnOK.DialogResult := System.Windows.Forms.DialogResult.OK;
  self.BtnOK.Location := new System.Drawing.Point(14, 266);
  self.BtnOK.Name := 'BtnOK';
  self.BtnOK.Size := new System.Drawing.Size(75, 23);
  self.BtnOK.TabIndex := 10;
  self.BtnOK.Text := 'Decompose';
  self.BtnOK.UseVisualStyleBackColor := true;
  self.LblRootAttributeName.AutoSize := true;
  self.LblRootAttributeName.Font := new System.Drawing.Font('Microsoft Sans Serif', 8.25, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, (238 as System.Byte));
  self.LblRootAttributeName.Location := new System.Drawing.Point(120, 18);
  self.LblRootAttributeName.Name := 'LblRootAttributeName';
  self.LblRootAttributeName.Size := new System.Drawing.Size(39, 13);
  self.LblRootAttributeName.TabIndex := 127;
  self.LblRootAttributeName.Text := 'Name';
  self.LblDecompositions.AutoSize := true;
  self.LblDecompositions.Location := new System.Drawing.Point(12, 80);
  self.LblDecompositions.Name := 'LblDecompositions';
  self.LblDecompositions.Size := new System.Drawing.Size(122, 13);
  self.LblDecompositions.TabIndex := 126;
  self.LblDecompositions.Text := 'Possible decompositions';
  self.LblRootAttribute.AutoSize := true;
  self.LblRootAttribute.Location := new System.Drawing.Point(12, 18);
  self.LblRootAttribute.Name := 'LblRootAttribute';
  self.LblRootAttribute.Size := new System.Drawing.Size(72, 13);
  self.LblRootAttribute.TabIndex := 125;
  self.LblRootAttribute.Text := 'Decomposing';
  self.LblArguments.AutoSize := true;
  self.LblArguments.Location := new System.Drawing.Point(12, 38);
  self.LblArguments.Name := 'LblArguments';
  self.LblArguments.Size := new System.Drawing.Size(57, 13);
  self.LblArguments.TabIndex := 132;
  self.LblArguments.Text := 'Arguments';
  self.LblSize.AutoSize := true;
  self.LblSize.Location := new System.Drawing.Point(12, 58);
  self.LblSize.Name := 'LblSize';
  self.LblSize.Size := new System.Drawing.Size(27, 13);
  self.LblSize.TabIndex := 133;
  self.LblSize.Text := 'Size';
  self.LblArgData.AutoSize := true;
  self.LblArgData.Location := new System.Drawing.Point(120, 38);
  self.LblArgData.Name := 'LblArgData';
  self.LblArgData.Size := new System.Drawing.Size(57, 13);
  self.LblArgData.TabIndex := 134;
  self.LblArgData.Text := 'Arguments';
  self.LblSizeData.AutoSize := true;
  self.LblSizeData.Location := new System.Drawing.Point(120, 58);
  self.LblSizeData.Name := 'LblSizeData';
  self.LblSizeData.Size := new System.Drawing.Size(27, 13);
  self.LblSizeData.TabIndex := 135;
  self.LblSizeData.Text := 'Size';
  self.PanelDecompositions.Anchor := (System.Windows.Forms.AnchorStyles.Top or System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left or System.Windows.Forms.AnchorStyles.Right as System.Windows.Forms.AnchorStyles);
  self.PanelDecompositions.AutoScroll := true;
  self.PanelDecompositions.Controls.Add(self.ViewDecompositions);
  self.PanelDecompositions.Location := new System.Drawing.Point(15, 96);
  self.PanelDecompositions.Name := 'PanelDecompositions';
  self.PanelDecompositions.Size := new System.Drawing.Size(566, 155);
  self.PanelDecompositions.TabIndex := 1;
  self.ViewDecompositions.CellEditUseWholeCell := false;
  self.ViewDecompositions.CheckedAspectName := '';
  self.ViewDecompositions.Columns.AddRange(array of System.Windows.Forms.ColumnHeader([self.ColCheck, self.ColNumber, self.ColAtt1, self.ColAtt2, self.ColClasses]));
  self.ViewDecompositions.Cursor := System.Windows.Forms.Cursors.Default;
  self.ViewDecompositions.Dock := System.Windows.Forms.DockStyle.Fill;
  self.ViewDecompositions.HasCollapsibleGroups := false;
  self.ViewDecompositions.HideSelection := false;
  self.ViewDecompositions.IsSearchOnSortColumn := false;
  self.ViewDecompositions.Location := new System.Drawing.Point(0, 0);
  self.ViewDecompositions.MultiSelect := false;
  self.ViewDecompositions.Name := 'ViewWeights';
  self.ViewDecompositions.ShowGroups := false;
  self.ViewDecompositions.ShowImagesOnSubItems := true;
  self.ViewDecompositions.Size := new System.Drawing.Size(566, 155);
  self.ViewDecompositions.TabIndex := 0;
  self.ViewDecompositions.UseCellFormatEvents := true;
  self.ViewDecompositions.UseCompatibleStateImageBehavior := false;
  self.ViewDecompositions.UseSubItemCheckBoxes := true;
  self.ViewDecompositions.View := System.Windows.Forms.View.Details;
  self.ViewDecompositions.Click += new System.EventHandler(self.ViewDecompositions_Click);
  self.ColCheck.AspectName := 'Checked';
  self.ColCheck.CheckBoxes := true;
  self.ColCheck.MaximumWidth := 100;
  self.ColCheck.MinimumWidth := 40;
  self.ColCheck.Sortable := false;
  self.ColCheck.Text := 'Select';
  self.ColCheck.TextAlign := System.Windows.Forms.HorizontalAlignment.Center;
  self.ColCheck.ToolTipText := 'Select decomposition';
  self.ColCheck.Width := 50;
  self.ColNumber.AspectName := 'Number';
  self.ColNumber.MaximumWidth := 150;
  self.ColNumber.MinimumWidth := 40;
  self.ColNumber.Text := 'Num.';
  self.ColNumber.TextAlign := System.Windows.Forms.HorizontalAlignment.Center;
  self.ColNumber.Width := 50;
  self.ColAtt1.AspectName := 'AttName1';
  self.ColAtt1.MinimumWidth := 50;
  self.ColAtt1.Text := 'Arg 1';
  self.ColAtt1.ToolTipText := 'First attribute';
  self.ColAtt1.Width := 80;
  self.ColAtt2.AspectName := 'AttName2';
  self.ColAtt2.MinimumWidth := 50;
  self.ColAtt2.Text := 'Arg 2';
  self.ColAtt2.ToolTipText := 'Second attribute';
  self.ColAtt2.Width := 80;
  self.ColClasses.AspectName := 'Classes';
  self.ColClasses.MaximumWidth := 70;
  self.ColClasses.MinimumWidth := 100;
  self.ColClasses.Text := 'Req. values';
  self.ColClasses.TextAlign := System.Windows.Forms.HorizontalAlignment.Center;
  self.ColClasses.ToolTipText := 'Required number of values for the intermediate attribute';
  self.ColClasses.Width := 70;
  self.AutoScaleDimensions := new System.Drawing.SizeF(6.0, 13.0);
  self.AutoScaleMode := System.Windows.Forms.AutoScaleMode.Font;
  self.ClientSize := new System.Drawing.Size(598, 301);
  self.Controls.Add(self.PanelDecompositions);
  self.Controls.Add(self.LblSizeData);
  self.Controls.Add(self.LblArgData);
  self.Controls.Add(self.LblSize);
  self.Controls.Add(self.LblArguments);
  self.Controls.Add(self.BtnCancel);
  self.Controls.Add(self.BtnOK);
  self.Controls.Add(self.LblRootAttributeName);
  self.Controls.Add(self.LblDecompositions);
  self.Controls.Add(self.LblRootAttribute);
  self.Name := 'FormDecomposeTables';
  self.StartPosition := System.Windows.Forms.FormStartPosition.CenterParent;
  self.Text := 'Decompose Decision Table';
  self.PanelDecompositions.ResumeLayout(false);
  (self.ViewDecompositions as System.ComponentModel.ISupportInitialize).EndInit();
  self.ResumeLayout(false);
  self.PerformLayout();
end;
{$ENDREGION}

end.