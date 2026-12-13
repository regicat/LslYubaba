// lslYubaba 改良版（2026-12-13、ちびハルカ作成）
// 元の regicat/LslYubaba の lslYubaba.lsl をもとに、
// 1) 名前を奪ったあと user をリセットして、次の人も契約できるようにした
// 2) 60秒以内に名前を書かなかった場合、空文字ではなく「千」と名付けるようにした
// 3) 後片付け（タイマー解除・リスナー削除・user リセット）を cleanup() にまとめた

integer lh = 0;
key user = NULL_KEY;

cleanup()
{
    llSetTimerEvent(0.0);
    if (lh > 0)
    {
        llListenRemove(lh);
        lh = 0;
    }
    user = NULL_KEY;
}

stealName(string name)
{
    // 名前を奪う
    string newName;
    integer len = llStringLength(name);
    if (len == 0)
    {
        llSay(PUBLIC_CHANNEL, "フン。名前も書けないのかい。仕方ないねぇ。");
        newName = "千";
    }
    else
    {
        llSay(PUBLIC_CHANNEL, "フン。" + name + "というのかい。贅沢な名だねぇ。");
        integer idx = (integer)llFrand((float)len);
        if (idx >= len) idx = len - 1;
        newName = llGetSubString(name, idx, idx);
    }
    llSay(PUBLIC_CHANNEL, "今からお前の名前は" + newName + "だ。いいかい、" + newName + "だよ。分かったら返事をするんだ、" + newName + "!!");
}

default
{
    touch_start(integer total_number)
    {
        key toucher = llDetectedKey(0);
        // 他の人が先にクリックしていた場合
        if (user != NULL_KEY && user != toucher)
        {
            llSay(PUBLIC_CHANNEL, "うるさいねえ、今忙しいんだ。ちょっとそこで待っといで。");
            return;
        }
        // 念のためリスナーが残ってないか調べて残っていたら削除
        if (lh > 0)
        {
            llListenRemove(lh);
            lh = 0;
        }
        llSay(0, "契約書だよ。そこに名前を書きな。");
        // クリック者のIDをuserに保存
        user = toucher;
        // リスナー生成
        lh = llListen(PUBLIC_CHANNEL, "", user, "");
        // 1分後のタイマーを設定
        llSetTimerEvent(60.0);
    }

    listen(integer channel, string avatarName, key id, string name)
    {
        // 名前を奪う
        stealName(name);
        cleanup();
    }

    timer()
    {
        if (user != NULL_KEY)
        {
            stealName("");
        }
        cleanup();
    }
}
