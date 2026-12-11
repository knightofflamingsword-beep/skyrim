Scriptname MilaCompanionWardrobeController extends Quest

Import UIExtensions

Quest Property DialogueFollowerQuest Auto
ReferenceAlias Property ManagedFollowerAlias Auto

Actor _managedFollower
Form[] _lockedForms
Int _lockedCount = 0
Bool _menuBusy = False

Event OnInit()
    _lockedForms = new Form[64]
EndEvent

Function OpenFor(Actor akTarget)
    If akTarget == None || !IsCurrentVanillaFollower(akTarget)
        Debug.Notification("Сила действует только на текущего напарника ванильной системы.")
        Return
    EndIf

    If _lockedForms == None
        _lockedForms = new Form[64]
    EndIf

    If _managedFollower != akTarget
        ReleaseManagedFollower()
        _managedFollower = akTarget
        _lockedForms = new Form[64]
        _lockedCount = 0

        If ManagedFollowerAlias != None
            ManagedFollowerAlias.ForceRefTo(akTarget)
        EndIf
    EndIf

    RegisterForSingleUpdate(2.0)
    ShowEquipmentMenu()
EndFunction

Bool Function IsCurrentVanillaFollower(Actor akActor)
    If DialogueFollowerQuest == None || akActor == None
        Return False
    EndIf

    ReferenceAlias followerAlias = DialogueFollowerQuest.GetAliasByName("Follower") as ReferenceAlias
    If followerAlias != None && followerAlias.GetActorReference() == akActor
        Return True
    EndIf

    Return False
EndFunction

Function ShowEquipmentMenu()
    If _menuBusy || _managedFollower == None
        Return
    EndIf

    UIListMenu menu = UIExtensions.GetMenu("UIListMenu") as UIListMenu
    If menu == None
        Debug.Notification("Не найдено меню UIExtensions.")
        Return
    EndIf

    _menuBusy = True
    Bool keepOpen = True

    While keepOpen && _managedFollower != None
        menu.ResetMenu()

        Int inventoryCount = _managedFollower.GetNumItems()
        Form[] visibleForms = new Form[inventoryCount]
        Int visibleCount = 0
        Int i = 0

        While i < inventoryCount && visibleCount < 120
            Form item = _managedFollower.GetNthForm(i)

            If (item as Armor) != None || (item as Weapon) != None
                String itemName = item.GetName()

                If itemName == ""
                    itemName = "Предмет без названия"
                EndIf

                If IsLocked(item)
                    itemName = "[ЗАКРЕПЛЕНО] " + itemName
                ElseIf _managedFollower.IsEquipped(item)
                    itemName = "[НАДЕТО] " + itemName
                Else
                    itemName = "[В ИНВЕНТАРЕ] " + itemName
                EndIf

                menu.AddEntryItem(itemName, -1, -1, False)
                visibleForms[visibleCount] = item
                visibleCount += 1
            EndIf

            i += 1
        EndWhile

        If visibleCount == 0
            menu.AddEntryItem("Нет доступной брони, одежды или оружия", -1, -1, False)
        EndIf

        menu.AddEntryItem("Закрыть", -1, -1, False)
        menu.OpenMenu()

        Int selectedIndex = menu.GetResultInt()
        menu.ResetMenu()

        If selectedIndex < 0 || selectedIndex >= visibleCount
            keepOpen = False
        Else
            ToggleEquipment(visibleForms[selectedIndex])
        EndIf
    EndWhile

    _menuBusy = False
EndFunction

Function ToggleEquipment(Form akItem)
    If akItem == None || _managedFollower == None
        Return
    EndIf

    If IsLocked(akItem)
        _managedFollower.EquipItem(akItem, False, True)
        RemoveLocked(akItem)
        Debug.Notification("Автоматический выбор снова разрешён для этого предмета.")
        Return
    EndIf

    Armor newArmor = akItem as Armor
    Weapon newWeapon = akItem as Weapon

    If newArmor != None
        RemoveConflictingArmor(newArmor)
    ElseIf newWeapon != None
        RemoveLockedWeapons()
    Else
        Return
    EndIf

    _managedFollower.EquipItem(akItem, True, True)
    AddLocked(akItem)
    Debug.Notification("Предмет экипирован и закреплён.")
EndFunction

Function RemoveConflictingArmor(Armor akNewArmor)
    If akNewArmor == None || _managedFollower == None
        Return
    EndIf

    Int newMask = akNewArmor.GetSlotMask()
    Int i = _lockedCount - 1

    While i >= 0
        Armor oldArmor = _lockedForms[i] as Armor

        If oldArmor != None
            Int oldMask = oldArmor.GetSlotMask()
            If Math.LogicalAnd(newMask, oldMask) != 0
                _managedFollower.UnequipItem(oldArmor, False, True)
                RemoveLockedAt(i)
            EndIf
        EndIf

        i -= 1
    EndWhile
EndFunction

Function RemoveLockedWeapons()
    Int i = _lockedCount - 1

    While i >= 0
        Weapon oldWeapon = _lockedForms[i] as Weapon

        If oldWeapon != None
            If _managedFollower != None
                _managedFollower.UnequipItem(oldWeapon, False, True)
            EndIf
            RemoveLockedAt(i)
        EndIf

        i -= 1
    EndWhile
EndFunction

Function AddLocked(Form akItem)
    If akItem == None || IsLocked(akItem) || _lockedCount >= _lockedForms.Length
        Return
    EndIf

    _lockedForms[_lockedCount] = akItem
    _lockedCount += 1
EndFunction

Function RemoveLocked(Form akItem)
    Int i = _lockedCount - 1

    While i >= 0
        If _lockedForms[i] == akItem
            RemoveLockedAt(i)
            Return
        EndIf
        i -= 1
    EndWhile
EndFunction

Function RemoveLockedAt(Int aiIndex)
    If aiIndex < 0 || aiIndex >= _lockedCount
        Return
    EndIf

    Int i = aiIndex
    While i < _lockedCount - 1
        _lockedForms[i] = _lockedForms[i + 1]
        i += 1
    EndWhile

    _lockedForms[_lockedCount - 1] = None
    _lockedCount -= 1
EndFunction

Bool Function IsLocked(Form akItem)
    If akItem == None || _lockedForms == None
        Return False
    EndIf

    Int i = 0
    While i < _lockedCount
        If _lockedForms[i] == akItem
            Return True
        EndIf
        i += 1
    EndWhile

    Return False
EndFunction

Function ReapplyLockedItems(Actor akActor)
    If akActor == None || akActor != _managedFollower || _lockedForms == None
        Return
    EndIf

    Int i = 0
    While i < _lockedCount
        Form item = _lockedForms[i]

        If item != None && akActor.GetItemCount(item) > 0 && !akActor.IsEquipped(item)
            akActor.EquipItem(item, True, True)
        EndIf

        i += 1
    EndWhile
EndFunction

Event OnUpdate()
    If _managedFollower == None
        Return
    EndIf

    If !IsCurrentVanillaFollower(_managedFollower)
        ReleaseManagedFollower()
        Return
    EndIf

    ReapplyLockedItems(_managedFollower)
    RegisterForSingleUpdate(2.0)
EndEvent

Function ReleaseManagedFollower()
    If _managedFollower != None
        Int i = 0

        While i < _lockedCount
            Form item = _lockedForms[i]

            If item != None && _managedFollower.GetItemCount(item) > 0
                _managedFollower.EquipItem(item, False, True)
            EndIf

            i += 1
        EndWhile
    EndIf

    If ManagedFollowerAlias != None
        ManagedFollowerAlias.Clear()
    EndIf

    _managedFollower = None
    _lockedForms = new Form[64]
    _lockedCount = 0
EndFunction
