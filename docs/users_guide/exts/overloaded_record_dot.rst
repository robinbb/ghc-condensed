.. _overloaded-record-dot:

Overloaded record dot
---------------------

.. extension:: OverloadedRecordDot
    :shortdesc: Allow ``.`` to be used for record field access.

    :since: 9.2.0

    Provides record '.' syntax e.g. ``x.foo``

When ``OverloadedRecordDot`` is enabled one can write ``a.b`` to mean the ``b`` field of the ``a`` record expression.

Example:

.. code-block:: haskell

  {-# LANGUAGE OverloadedRecordDot #-}

  data Person = Person { name :: String }
  data Company = Company { name :: String, owner :: Person }

  main = do
    let c = Company { name = "Acme Corp."
                    , owner = Person { name = "Wile E. Coyote" } }
    print $ c.name ++ " is run by " ++ c.owner.name

You may also write ``(.b)`` to mean a function that "projects the ``b`` field from its argument". For example, ``(.b) a`` means the same thing as ``a.b``).

``OverloadedRecordDot`` is implemented by desugaring record ``.`` expressions to applications of whatever ``getField`` is in scope (the syntax is rebindable, see :ref:`rebindable-syntax`): ``GHC.Records.getField`` when the module imports it, or a ``getField`` implementation of your own.

When considering ``a.b``, the ``b`` field that is meant is determined by solving ``HasField`` constraints. See :ref:`solving-hasfield-constraints`.
