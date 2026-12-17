{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE UndecidableInstances #-}

import GHC.TypeLits

data C = A | B

class Err (a :: C)

instance (TypeError ('Text "uh-oh")) => Err 'A
instance Err 'B
