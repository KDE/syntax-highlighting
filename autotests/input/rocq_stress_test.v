(* ==========================================================================
Rocq Syntax Highlighter Stress Test
Compile with
rocq compile -Q . "" rocq_stress_test.v
========================================================================== *)

(* Following https://invent.kde.org/frameworks/syntax-highlighting#licensing                  *)
(* SPDX-FileCopyrightText: 2026 Clément Aubert <clement.aubert@math.cnrs.fr> and Deivid Vale  *)
(* SPDX-License-Identifier: MIT                                                               *)

(* Testing comments. *)

(** This is a documentation comment, with (* nested comment *),
    a "string" and a few keywords: Module, Inductive, Definition.
    We can also have stars ( * ) and parenthesis (()).
    *)

(* String literal w/ escapes. *)

From Stdlib Require Import String. (* Strings support *)

Definition stress_string : string :=
  "String with ""nested quotes"",  %s formatting characters, 'single quotes', \' escape \\. (* simulation *)".

(* Testing unicode support. *)

Definition α := 0.

Notation "x ⊕ y" := (x + y) (at level 50).
Definition test := 1 ⊕ 2.

Reserved Notation "A ⊧ B ⤳ C" (at level 80, B at next level).

(* Testing lists *)

Require Import Stdlib.Lists.List.

Section TestingList.
  Context {A : Type} (compare : A -> A -> bool).

  Variable (default_val : A).

  Fixpoint deep_nested_match (depth : nat) (l : list A) : A :=
    match depth with
    | O => match l with
           | nil => default_val
           | x :: _ => x  (* Comment inside pattern matching *)
           end
    | S n =>
        let '(_, value) := (n, deep_nested_match n l) in
        value
    end.
End TestingList.

(* Simple proof block. *)

Lemma prop : forall (P Q : Prop), P -> Q -> P /\ Q.
Proof.
  intros P Q (* Comment in middle of proof. *) hp hq.
  split; [exact hp | exact hq].
Qed.

(* Inductions, nested comments, nested induction cases, modules, … *)

From Stdlib Require Import Arith.PeanoNat Unicode.Utf8 Strings.String Lia.

Module Staircase.
  Module Triangular.
    (** Each row adds one more cell than the row before it.
        (* Lexer probe: [End Triangular.] is still inside a comment. *)
        The outer comment continues here. *)
    Fixpoint triangle (n : nat) : nat :=
      match n with
      | 0 => 0
      | S k => triangle k + S k
      end.

    Declare Scope triangle_scope.
    Delimit Scope triangle_scope with tri.
    Notation "'△' n" := (triangle n)
      (at level 35, right associativity) : triangle_scope.
    Local Open Scope triangle_scope.

    Inductive Rows : nat → nat → Prop :=
    | empty_rows : Rows 0 0
    | add_row : ∀ n cells, Rows n cells → Rows (S n) (cells + S n).

    Section Graph.
      Theorem rows_spec : ∀ n cells, Rows n cells ↔ cells = △ n.
      Proof.
        intros n cells. split.
        - intro derivation.
          induction derivation as [| k c previous IH].
          + reflexivity.
          + cbn [triangle]. now rewrite IH.
        - intro H. subst cells.
          induction n as [| k IH].
          + exact empty_rows.
          + cbn [triangle]. now apply add_row.
      Qed.
    End Graph.

    Module Identities.
      Theorem twice_triangle : ∀ n, 2 * (△ n) = n * S n.
      Proof.
        intro n. induction n as [| k IH].
        - reflexivity.
        - change (2 * (triangle k + S k) = S k * S (S k)).
          nia.
      Qed.

      Theorem split_triangle : ∀ m n,
        △ (m + n) = △ m + △ n + m * n.
      Proof.
        intros m n.
        pose proof (twice_triangle (m + n)) as Hsum.
        pose proof (twice_triangle m) as Hm.
        pose proof (twice_triangle n) as Hn.
        nia.
      Qed.
    End Identities.

    Section Examples.
      Example six_rows : Rows 6 21.
      Proof.
        apply (proj2 (rows_spec 6 21)). reflexivity.
      Qed.

      (* The period, comment delimiters and doubled quotes are string data. *)
      Definition lexer_sample : string :=
        "Qed. (* still a string *) ""△"""%string.
    End Examples.
  End Triangular.
End Staircase.

