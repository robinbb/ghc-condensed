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
because ``A`` does not export ``g``. Hiding something the imported module
does not export is an error (see :ref:`dodgy imports <dodgy-imports>`), as
is importing ``T(..)`` for a ``T`` the module exports abstractly.


