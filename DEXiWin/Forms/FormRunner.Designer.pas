namespace DexiWin;

interface

{$HIDE H7}

uses
  System.Drawing,
  System.Collections,
  System.Windows.Forms,
  System.ComponentModel;

type
  FormRunner = public partial class
  {$REGION Windows Form Designer generated fields}
  private
    BarProgress: System.Windows.Forms.ProgressBar;
    LblMessage: System.Windows.Forms.Label;
    BtnClose: System.Windows.Forms.Button;
    BtnCancel: System.Windows.Forms.Button;
    
    var components: System.ComponentModel.Container := nil;
    method InitializeComponent;
  {$ENDREGION}
  end;

implementation

{$REGION Windows Form Designer generated code}
method FormRunner.InitializeComponent;
begin
  self.BarProgress := new System.Windows.Forms.ProgressBar();
  self.LblMessage := new System.Windows.Forms.Label();
  self.BtnClose := new System.Windows.Forms.Button();
  self.BtnCancel := new System.Windows.Forms.Button();
  self.SuspendLayout();
  self.BarProgress.Anchor := (System.Windows.Forms.AnchorStyles.Top or System.Windows.Forms.AnchorStyles.Left or System.Windows.Forms.AnchorStyles.Right as System.Windows.Forms.AnchorStyles);
  self.BarProgress.Location := new System.Drawing.Point(12, 38);
  self.BarProgress.Name := 'BarProgress';
  self.BarProgress.Size := new System.Drawing.Size(306, 23);
  self.BarProgress.TabIndex := 0;
  self.LblMessage.AutoSize := true;
  self.LblMessage.Location := new System.Drawing.Point(12, 12);
  self.LblMessage.Name := 'LblMessage';
  self.LblMessage.Size := new System.Drawing.Size(50, 13);
  self.LblMessage.TabIndex := 1;
  self.LblMessage.Text := 'Message';
  self.BtnClose.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Left as System.Windows.Forms.AnchorStyles);
  self.BtnClose.DialogResult := System.Windows.Forms.DialogResult.OK;
  self.BtnClose.Location := new System.Drawing.Point(12, 78);
  self.BtnClose.Name := 'BtnClose';
  self.BtnClose.Size := new System.Drawing.Size(75, 23);
  self.BtnClose.TabIndex := 2;
  self.BtnClose.Text := 'Close';
  self.BtnClose.UseVisualStyleBackColor := true;
  self.BtnClose.Visible := false;
  self.BtnCancel.Anchor := (System.Windows.Forms.AnchorStyles.Bottom or System.Windows.Forms.AnchorStyles.Right as System.Windows.Forms.AnchorStyles);
  self.BtnCancel.Location := new System.Drawing.Point(243, 78);
  self.BtnCancel.Name := 'BtnCancel';
  self.BtnCancel.Size := new System.Drawing.Size(75, 23);
  self.BtnCancel.TabIndex := 3;
  self.BtnCancel.Text := 'Cancel';
  self.BtnCancel.UseVisualStyleBackColor := true;
  self.BtnCancel.Click += new System.EventHandler(self.BtnCancel_Click);
  self.AutoScaleDimensions := new System.Drawing.SizeF(6.0, 13.0);
  self.AutoScaleMode := System.Windows.Forms.AutoScaleMode.Font;
  self.ClientSize := new System.Drawing.Size(330, 115);
  self.Controls.Add(self.BtnCancel);
  self.Controls.Add(self.BtnClose);
  self.Controls.Add(self.LblMessage);
  self.Controls.Add(self.BarProgress);
  self.Name := 'FormRunner';
  self.StartPosition := System.Windows.Forms.FormStartPosition.CenterParent;
  self.Text := 'FormRunner';
  self.Shown += new System.EventHandler(self.FormRunner_Shown);
  self.ResumeLayout(false);
  self.PerformLayout();
end;
{$ENDREGION}

end.