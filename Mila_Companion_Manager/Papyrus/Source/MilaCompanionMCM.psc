Scriptname MilaCompanionMCM extends SKI_ConfigBase

MilaCompanionManager Property CompanionManager Auto

Int _immortalityOption = -1

Event OnConfigInit()
    ModName = "Mila's Companion Manager"
    Pages = new String[1]
    Pages[0] = "General"
EndEvent

Event OnPageReset(String a_page)
    SetTitleText("Mila's Companion Manager")
    SetCursorFillMode(TOP_TO_BOTTOM)

    If CompanionManager == None
        AddTextOption("Ошибка", "Менеджер не назначен")
        Return
    EndIf

    _immortalityOption = AddToggleOption("Бессмертие напарников", CompanionManager.IsImmortalityEnabled())
EndEvent

Event OnOptionSelect(Int a_option)
    If a_option == _immortalityOption && CompanionManager != None
        Bool newState = !CompanionManager.IsImmortalityEnabled()
        CompanionManager.SetImmortalityEnabled(newState)
        SetToggleOptionValue(a_option, newState)
    EndIf
EndEvent

Int Function GetVersion()
    Return 1
EndFunction
