unit UserScript;

{ Mila's Immortal Companions - Skyrim Legendary Edition
  Creates a small ESP override for DialogueFollower.

  Run this script on the vanilla DialogueFollower (QUST) record in TES5Edit.
  It changes only the Follower and Animal quest aliases:
    - clears Protected (0x400)
    - sets Essential (0x040)
  All other alias flags are preserved.
}

function Initialize: Integer;
begin
  Result := 0;
end;

function Process(e: IInterface): Integer;
var
  sourceQuest: IInterface;
  patchFile: IInterface;
  patchQuest: IInterface;
  aliases: IInterface;
  alias: IInterface;
  flags: IInterface;
  masters: TStringList;
  aliasName: string;
  oldFlags: Integer;
  newFlags: Integer;
  i: Integer;
  foundFollower: Boolean;
  foundAnimal: Boolean;
  changedCount: Integer;
begin
  Result := 0;

  if Signature(e) <> 'QUST' then begin
    AddMessage('Mila Immortal Companions: select the DialogueFollower quest record (QUST) and run the script again.');
    Exit;
  end;

  if EditorID(e) <> 'DialogueFollower' then begin
    AddMessage('Mila Immortal Companions: the selected quest is not DialogueFollower. No changes made.');
    Exit;
  end;

  if Assigned(FileByName('Mila_Immortal_Companions.esp')) then begin
    AddMessage('Mila Immortal Companions: Mila_Immortal_Companions.esp is already loaded. Remove/rename the existing output before generating it again.');
    Exit;
  end;

  { Use the winning override so existing DialogueFollower changes from
    other installed mods are carried into this compatibility patch. }
  sourceQuest := WinningOverride(e);
  aliases := ElementByName(sourceQuest, 'Aliases');

  if not Assigned(aliases) then begin
    AddMessage('Mila Immortal Companions: the DialogueFollower record has no Aliases group. No plugin created.');
    Exit;
  end;

  foundFollower := False;
  foundAnimal := False;

  { Validate the two expected vanilla aliases before creating the ESP. }
  for i := 0 to ElementCount(aliases) - 1 do begin
    alias := ElementByIndex(aliases, i);
    aliasName := GetElementEditValues(alias, 'ALID - Alias Name');

    if (aliasName = 'Follower') or (aliasName = 'Animal') then begin
      flags := ElementByName(alias, 'FNAM - Flags');
      if not Assigned(flags) then begin
        AddMessage('Mila Immortal Companions: alias ' + aliasName + ' has no FNAM flags field. No plugin created.');
        Exit;
      end;

      if aliasName = 'Follower' then
        foundFollower := True;
      if aliasName = 'Animal' then
        foundAnimal := True;
    end;
  end;

  if not foundFollower or not foundAnimal then begin
    AddMessage('Mila Immortal Companions: could not find both expected aliases (Follower and Animal). No plugin created.');
    Exit;
  end;

  { Create a new ESP and add every master required by the winning source record. }
  patchFile := AddNewFileName('Mila_Immortal_Companions.esp');
  if not Assigned(patchFile) then begin
    AddMessage('Mila Immortal Companions: xEdit could not create the output ESP.');
    Exit;
  end;

  AddMasterIfMissing(patchFile, GetFileName(GetFile(sourceQuest)));
  masters := TStringList.Create;
  try
    ReportRequiredMasters(sourceQuest, masters, True, False);
    for i := 0 to masters.Count - 1 do
      AddMasterIfMissing(patchFile, masters[i]);
  finally
    masters.Free;
  end;
  SortMasters(patchFile);

  { Copy the entire winning QUST record as an override, then alter only
    the two alias flag fields in the copied record. }
  patchQuest := wbCopyElementToFile(sourceQuest, patchFile, False, True);
  if not Assigned(patchQuest) then begin
    AddMessage('Mila Immortal Companions: failed to copy DialogueFollower into the new ESP.');
    Exit;
  end;

  aliases := ElementByName(patchQuest, 'Aliases');
  changedCount := 0;

  for i := 0 to ElementCount(aliases) - 1 do begin
    alias := ElementByIndex(aliases, i);
    aliasName := GetElementEditValues(alias, 'ALID - Alias Name');

    if (aliasName = 'Follower') or (aliasName = 'Animal') then begin
      flags := ElementByName(alias, 'FNAM - Flags');
      oldFlags := GetNativeValue(flags);
      newFlags := (oldFlags and not $400) or $40;

      if oldFlags <> newFlags then begin
        SetNativeValue(flags, newFlags);
        changedCount := changedCount + 1;
      end;

      AddMessage('Mila Immortal Companions: ' + aliasName + ' alias flags updated (Protected off, Essential on).');
    end;
  end;

  AddMessage('Mila Immortal Companions: patch generated. Changed aliases: ' + IntToStr(changedCount) + '.');
  AddMessage('Press Ctrl+S in xEdit to save Mila_Immortal_Companions.esp, then enable it in your mod manager.');
end;

end.
