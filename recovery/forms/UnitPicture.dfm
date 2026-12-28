object FormPicture: TFormPicture
  Left = 290
  Top = 113
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Пазааk. Picture. У Вас: 0k.'
  ClientHeight = 350
  ClientWidth = 750
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poMainFormCenter
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object img_pct_img: TImage
    Left = 0
    Top = 0
    Width = 1050
    Height = 490
    Visible = False
  end
  object img_pct_msk: TImage
    Left = 0
    Top = 0
    Width = 1050
    Height = 490
    Visible = False
  end
  object img_pctr: TImage
    Left = 0
    Top = 0
    Width = 750
    Height = 350
    OnMouseDown = img_pctrMouseDown
  end
end
