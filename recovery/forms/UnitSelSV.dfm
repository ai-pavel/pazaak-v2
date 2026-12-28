object FormSelSV: TFormSelSV
  Left = 694
  Top = 142
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Пазааk. Выбор ставки и противника'
  ClientHeight = 250
  ClientWidth = 350
  Color = 14215660
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clNavy
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = [fsBold]
  OldCreateOrder = False
  Position = poMainFormCenter
  OnHide = FormHide
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object img_bg_SelSV: TImage
    Left = 0
    Top = 0
    Width = 350
    Height = 250
    Transparent = True
  end
  object lbl_Stav: TLabel
    Left = 132
    Top = 111
    Width = 45
    Height = 13
    Caption = 'Ставка:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clSilver
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    Transparent = True
  end
  object shp_Avat: TShape
    Left = 48
    Top = 61
    Width = 66
    Height = 66
  end
  object lbl_Oppo_s: TLabel
    Left = 49
    Top = 46
    Width = 254
    Height = 13
    AutoSize = False
    Caption = 'Имя противника'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clSilver
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    Transparent = True
  end
  object img_Avat: TImage
    Left = 49
    Top = 62
    Width = 64
    Height = 64
    ParentShowHint = False
    ShowHint = False
  end
  object btn_RndAvt: TSpeedButton
    Left = 47
    Top = 129
    Width = 68
    Height = 17
    Caption = 'случайно'
    Flat = True
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -9
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    OnClick = btn_RndAvtClick
  end
  object lbl_Credits_s: TLabel
    Left = 132
    Top = 79
    Width = 170
    Height = 13
    AutoSize = False
    Caption = 'Кредиты: 1000k'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clSilver
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    Transparent = True
  end
  object lbl_Oppo_t: TLabel
    Left = 48
    Top = 45
    Width = 254
    Height = 13
    AutoSize = False
    Caption = 'Имя противника'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    Transparent = True
  end
  object lbl_Credits_t: TLabel
    Left = 131
    Top = 78
    Width = 170
    Height = 13
    AutoSize = False
    Caption = 'Кредиты: 1000k'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    Transparent = True
  end
  object btn_Ok: TButton
    Left = 64
    Top = 174
    Width = 100
    Height = 24
    Caption = 'Ok'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    OnClick = btn_OkClick
  end
  object btn_Cancel: TButton
    Left = 184
    Top = 174
    Width = 100
    Height = 24
    Caption = 'Отмена'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -11
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    OnClick = btn_CancelClick
  end
  object lbledt_Stav: TLabeledEdit
    Left = 180
    Top = 106
    Width = 121
    Height = 21
    Color = clWhite
    EditLabel.Width = 45
    EditLabel.Height = 13
    EditLabel.Caption = 'Ставка:'
    EditLabel.Transparent = True
    LabelPosition = lpLeft
    LabelSpacing = 4
    MaxLength = 5
    TabOrder = 2
    Text = '100'
    OnKeyPress = lbledt_StavKeyPress
  end
end
