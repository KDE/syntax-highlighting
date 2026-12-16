http://docutils.sourceforge.net/docs/ref/rst/restructuredtext.html

A heading
#########

:field:     A field
    On another line, *with inline* **markup**.
:py:field:  A field with a colon (not handled correctly, currently)
:and space:

.. comment

text

.. multi-line
    comment

text again

..
    also multiline comment
..

.. directive:: argument another
    :option: value

    Directive content.

.. py:function:: a directive with a colon
    :py:option: an option with a colon (not handled correctly, currently)
    :option a: an option with a space

.. code-block::

    A code block

.. code::

    But this is a code block, too.

Inline ``code``, :ref:`interpreted role`, `trailing`:ref:,
:py:ref:`role with a colon`. The `default interpreted role` and regular text
after.

A reference_, `link <https://kde.org>`_ Plain link: https://kde.org. `An anonymous link <https://kde.org>`__. A footnote
reference [1]_.

.. [1] Footnote content

A text block.

    Block quote

    -- attribution

-   A list
-   Another item

    -   Sub item
    -   More

1.  Ordered
2.  list

Definition title
    Definition description
Definition title
    Definition description

(``code between parentheses``)

.. code-block:: python
    :linenos:
    :caption: Code in a language

    def greet(name):
        return f"Hello, {name}!"  # A comment

    print(greet("world"))

Text after the code.

.. code:: rust

    fn main() { let x = 1; }

.. code:: cpp

    int main() { return 0; }

.. code-block:: html

    <p class="note">Text</p>

- A list item with code:

  .. sourcecode:: bash

      ls -l "$HOME"

  More text of the item.

.. code-block:: unknown-language

    Plain code

.. code-block:: json
