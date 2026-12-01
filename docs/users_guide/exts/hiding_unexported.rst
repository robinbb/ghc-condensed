.. _hiding-unexported:

Hiding things the imported module doesn't export
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Technically in Haskell 2010 this is illegal: ::

    module A( f ) where
      f = True

    module B where
      import A hiding( g )  -- A does not export g
      g = f

The ``import A hiding( g )`` in module ``B`` is an error
(`Haskell Report,
5.3.1 <https://www.haskell.org/onlinereport/haskell2010/haskellch5.html#x11-1020005.3.1>`__)
because ``A`` does not export ``g``. GHC used to allow it, in the
interests of supporting backward compatibility (a newer version of ``A``
might export ``g``, and ``B`` would work in either case), with the warning
``-Wdodgy-imports`` to point it out. This compiler rejects it: hiding
something the imported module does not export is an error with no flag
(see :ref:`dodgy imports <dodgy-imports>`), as is importing ``T(..)`` for
a ``T`` the module exports abstractly.


