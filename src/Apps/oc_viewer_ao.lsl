/*
This file is a part of OpenCollar.
Copyright ©2026

: Contributors :

The Aurora Viewer contributors
    *Dec 2026  -   Created script: bridge the collar's AO pause to the
                   viewer's standing-pose control.

et al.
Licensed under the GPLv2. See LICENSE for full details.
https://github.com/OpenCollarTeam/OpenCollar
*/


// The viewer's OpenCollar integration pairs with the collar through
// oc_api's "OpenCollar=Yes" handshake, then listens on the owner-derived
// channel for ZHAO_STANDOFF / ZHAO_STANDON. This script only disables the
// viewer AO's standing overrides while the collar plays its own animation;
// the walk, run and flight overrides keep working.
//
// It must live in the collar root, the prim that sends "OpenCollar=Yes";
// the viewer filters its listener to that exact sender.

integer AO_SETOVERRIDE = 40501;

key     g_kWearer;
integer g_iChannel;
integer g_iStandsOff;

send(integer off)
{
    if (g_iChannel == 0) return;
    if (off == g_iStandsOff) return;
    g_iStandsOff = off;
    if (off) llRegionSayTo(g_kWearer, g_iChannel, "ZHAO_STANDOFF");
    else     llRegionSayTo(g_kWearer, g_iChannel, "ZHAO_STANDON");
}

default
{
    on_rez(integer start)
    {
        llResetScript();
    }

    state_entry()
    {
        g_kWearer = llGetOwner();
        // The same owner-derived channel as oc_api.
        g_iChannel = -llAbs((integer)("0x" + llGetSubString((string)g_kWearer, 30, -1)));
        g_iStandsOff = FALSE;
        // Clear a stand pause left by an earlier collar or a script reset.
        if (g_iChannel != 0) llRegionSayTo(g_kWearer, g_iChannel, "ZHAO_STANDON");
    }

    attach(key wearer)
    {
        if (wearer) llResetScript();
        else send(FALSE); // detaching: restore the viewer's stands
    }

    changed(integer change)
    {
        if (change & CHANGED_OWNER) llResetScript();
    }

    link_message(integer sender, integer num, string msg, key id)
    {
        if (num != AO_SETOVERRIDE) return;
        msg = llToLower(msg);
        if (msg == "off") send(TRUE);   // the collar starts a pose
        else if (msg == "on") send(FALSE); // the collar stops posing or moves
    }
}
