# Сборка Mila's Companion Manager для Skyrim LE

Это руководство описывает создание ESP и привязку Papyrus-скриптов в Creation Kit. Одних PSC-файлов недостаточно: движку нужны скомпилированные PEX, а квесты, алиасы, магические эффекты и MCM-регистрация должны существовать в ESP.

## Требования

- Skyrim Legendary Edition (32-bit).
- SKSE 1.7.3 для Skyrim LE.
- SkyUI 5.1 для Skyrim LE.
- UIExtensions 1.2.0 для оригинального Skyrim (LE), не сборка для Special Edition.
- Creation Kit для Skyrim LE и Papyrus Compiler.
- Исходники Papyrus из SKSE, SkyUI и UIExtensions в папке Scripts\Source.

SSE/AE-версии SKSE, SkyUI или UIExtensions нельзя автоматически считать совместимыми с LE.

## 1. Компиляция исходников

Скопировать PSC из Papyrus/Source в Data/Scripts/Source. Убедиться, что компилятор видит источники SKSE, SkyUI и UIExtensions. Скомпилировать:

- MilaCompanionManager.psc
- MilaCompanionLoadListener.psc
- MilaCompanionMCM.psc
- MilaCompanionWardrobeController.psc
- MilaCompanionWardrobeEffect.psc
- MilaCompanionWardrobeAlias.psc

Для MCM-скрипта необходимы SkyUI headers; для UIListMenu — UIExtensions headers; для GetNumItems, GetNthForm, GetAliasByName и Armor.GetSlotMask — SKSE LE headers.

## 2. Основной квест менеджера

Создать в ESP квест MilaCompanionManagerQuest. Включить Start Game Enabled и прикрепить скрипт MilaCompanionManager.

Настроить свойства:

- DialogueFollowerQuest — ванильный квест DialogueFollower.
- EssentialFollower — алиас EssentialFollower.
- ProtectedFollower — алиас ProtectedFollower.
- EssentialAnimal — алиас EssentialAnimal.
- ProtectedAnimal — алиас ProtectedAnimal.
- WardrobePower — заклинание MilaWardrobePower.

Создать в квесте четыре Reference Alias с Fill Type = None и Optional включённым. Они изначально остаются пустыми:

- EssentialFollower — включить флаг Essential.
- ProtectedFollower — включить флаг Protected.
- EssentialAnimal — включить флаг Essential.
- ProtectedAnimal — включить флаг Protected.

Добавить алиас Player, настроенный на PlayerRef. Прикрепить к нему MilaCompanionLoadListener и назначить свойство CompanionManager ссылкой на MilaCompanionManagerQuest.

## 3. Совместимость с DialogueFollower

Создать override ванильного квеста DialogueFollower. В его алиасах Follower и Animal снять флаг Protected. Не устанавливать на них Essential.

Это важно: защиту переключают динамические алиасы нашего квеста. Когда MCM включён, текущие Follower и Animal помещаются в Essential-алиасы. Когда выключен — в Protected-алиасы, чтобы сохранить обычное поведение Skyrim, при котором напарника может убить игрок.

Менеджер проверяет текущие заполнения DialogueFollower раз в две секунды и обновляет guard-алиасы. Это закрывает смену напарника, найм и увольнение без отдельного скрипта на каждом NPC.

## 4. MCM

Создать отдельный Start Game Enabled квест MilaCompanionMCMQuest и прикрепить MilaCompanionMCM. Назначить свойство CompanionManager ссылкой на MilaCompanionManagerQuest.

В MCM предусмотрен ровно один переключатель: «Бессмертие напарников». Не добавлять отдельные переключатели для животных, гуманоидов или экипировки.

## 5. Сила Mila's Wardrobe

Создать Magic Effect MilaWardrobeMGEF:

- Archetype: Script.
- Casting Type: Fire and Forget.
- Delivery: Target Actor.
- Hostile: выключено.
- Прикрепить MilaCompanionWardrobeEffect.
- Назначить свойство WardrobeController ссылкой на MilaCompanionWardrobeQuest.

Создать Lesser Power MilaWardrobePower с этим эффектом. Менеджер выдаёт силу игроку при запуске и загрузке игры.

Создать Start Game Enabled квест MilaCompanionWardrobeQuest с прикреплённым MilaCompanionWardrobeController. Назначить свойства:

- DialogueFollowerQuest — ванильный DialogueFollower.
- ManagedFollowerAlias — алиас ManagedFollower.

Создать Reference Alias ManagedFollower с Fill Type = None и Optional включённым. Прикрепить MilaCompanionWardrobeAlias и назначить его свойство WardrobeController ссылкой на MilaCompanionWardrobeQuest.

Игрок сначала передаёт вещи NPC через обычное окно торговли, затем наводит прицел на активного гуманоидного напарника и применяет Mila's Wardrobe. Откроется список его брони, одежды и оружия из инвентаря. Выбор предмета экипирует его и включает preventRemoval. Повторный выбор снимает закрепление. При выборе конфликтующей брони старый закреплённый предмет того же слота снимается.

В первой версии управление экипировкой предусмотрено для одного активного гуманоидного напарника ванильной системы. Животные получают бессмертие, но не открывают гардероб. В списке закрепляется до одной формы Weapon одновременно; щиты относятся к Armor. Armor включает как броню, так и одежду. Флаг preventRemoval не следует считать абсолютной блокировкой против других скриптов, RemoveAllItems или ручного перемещения предмета игроком — поэтому контроллер повторно применяет набор и эти сценарии нужно проверять.

## 6. Обязательная проверка

Не считать ESP готовым, пока не пройдены тесты:

1. Компиляция всех шести PSC без ошибок на LE-компиляторе.
2. Проверка MCM: в меню ровно один toggle; переключение меняет состояние менеджера.
3. При включении живой follower и animal попадают в Essential aliases.
4. При выключении Essential aliases очищаются, а Protected aliases получают тех же персонажей.
5. Проверка смены спутника, увольнения, повторного найма и загрузки сохранения.
6. Передать Лидии две брони с разными слотами и конфликтующую броню; проверить закрепление и снятие.
7. Передать два вида оружия; закрепить один и проверить поведение в бою.
8. Проверить, что после увольнения блокировка выбранных предметов снимается.
9. Проверить сохранение / загрузку, переход между ячейками и fast travel.
10. Проверить животного компаньона отдельно.

## Текущее состояние

Репозиторий содержит исходные PSC и описание структуры плагина. Они ещё не компилировались в PEX и не тестировались в Skyrim LE. Готового ESP в репозитории нет. До успешной компиляции и внутриигровых тестов это экспериментальная разработка, а не релиз.
