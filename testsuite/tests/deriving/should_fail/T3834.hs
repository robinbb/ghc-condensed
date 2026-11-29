{-# LANGUAGE Haskell2010 #-}

{-# LANGUAGE StandaloneDeriving #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
class C a
instance C Int

newtype T = T Int
deriving instance C T

