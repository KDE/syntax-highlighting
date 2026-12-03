/*
Dafny Syntax Highlighter Stress Test
Compile with
dafny verify dafny_stress_test.dfy 
*/

/* Following https://invent.kde.org/frameworks/syntax-highlighting#licensing   */
/* SPDX-FileCopyrightText: 2026 Clément Aubert <clement.aubert@math.cnrs.fr>   */
/* SPDX-License-Identifier: BSD-3-Clause                                       */

/* Testing comments. */

/* This is a documentation comment, with /* nested comment */,
    a "string" and a few keywords: lemma, requires, forall.
    We can also have in-line comments //, stars *  and parenthesis (()).
*/

/* String literal w/ escapes. */

method Test(){
  var s1 :=  "String with \"nested quotes\", 'single quotes', \' escape \\, /* comments */";
}

// The rest of this file comes from
// https://aubert.info/teaching/2026/fall/csci8320/
// and is a solution to the  VerifyThis! 2025 challenge, 
// presented at
// https://verifythis.github.io/onsite/archive/2025/challenges/verifyThis2025-Challenge-1.pdf


// "Mixed" pigeon axiom:
// input is an array,
// ensures involves sequence.

lemma {:axiom} Pigeon(a: array<int>)
  requires forall k {:trigger k in a[..]} :: 0 <= k < a.Length
                                             ==> k in a[..]
  ensures a.Length !in a[..]

// "Sequence" pigeon axiom:
// input is a sequence,
// ensures involves sequence.

lemma {:axiom} PigeonS(s: seq<int>)
  requires forall k {:trigger k in s} :: 0 <= k < |s| ==> k in s
  ensures !(|s| in s)

// "Array" pigeon axiom:
// input is an array,
// ensures involves array.

// Getting a trigger requires to define a "Find"
// function to limit the search space:

ghost function Find(a: array<int>, k: int) : int
  reads a
  requires exists index :: 0 <= index < a.Length
                           && a[index] == k
  ensures 0 <= Find(a, k) < a.Length
          && a[Find(a, k)] == k
{
  var index :| 0 <= index < a.Length && a[index] == k;
  index
}

lemma {:axiom} PigeonA(a: array<int>)
  requires forall k {:trigger Find(a, k)} ::
             0 <= k < a.Length ==>
               exists index {:trigger a[index]}
                 :: 0 <= index < a.Length
                    && a[index] == k
  ensures forall index {:trigger a[index]} ::
            0 <= index < a.Length
            ==> a[index] != a.Length

method swap(a: array<int>, i: int, j: int)
  requires 0 <= i < a.Length && 0 <= j < a.Length
  modifies a
  ensures a[i] == old(a[j]) && a[j] == old(a[i])
  ensures forall k :: 0 <= k < a.Length && k != i && k != j
                      ==> a[k] == old(a[k])
  ensures multiset(a[..]) == multiset(old(a[..]))
{
  var tmp := a[i];
  a[i] := a[j];
  a[j] := tmp;
}

ghost function Misplaced(a: array<int>): set<int>
  reads a
{
  set i | 0 <= i < a.Length && a[i] != i
}


method mex2(a: array<int>) returns (mex: int)
  modifies a
  ensures multiset(a[..]) == multiset(old(a[..]))
  ensures 0 <= mex <= a.Length
  ensures mex !in a[..]
  ensures forall index :: 0 <= index < a.Length ==> a[index] != mex
  ensures forall val :: 0 <= val < mex ==> val in a[..]
{
  var i := 0;
  while i < a.Length
    invariant 0 <= i <= a.Length
    invariant multiset(a[..]) == multiset(old(a[..]))
    invariant forall j :: 0 <= j < i && 0 <= a[j] < a.Length
                          ==> a[a[j]] == a[j]
    decreases a.Length - i, Misplaced(a)
  {
    if (a[i] < 0 || a[i] >= a.Length || a[a[i]] == a[i]) {
      i := i + 1;
    } else if (a[i] < i) {
      swap(a, i, a[i]);
      i := i + 1;
    } else {
      assert a[i] in Misplaced(a);
      swap(a, i, a[i]);
    }
  }
  i := 0;
  while i < a.Length
    invariant 0 <= i <= a.Length
    invariant forall j :: 0 <= j < i ==> j in a[..]
  {
    if a[i] != i {
      mex := i;
      return;
    }
    i := i + 1;
  }
  Pigeon(a);
  mex := a.Length;
}
