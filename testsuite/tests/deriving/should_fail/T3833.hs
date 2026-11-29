{-# LANGUAGE Haskell2010 #-}

{-# LANGUAGE StandaloneDeriving #-}
-- {-# LANGUAGE GeneralizedNewtypeDeriving #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Monoid

newtype DecodeMap e = DecodeMap [e]

deriving instance Monoid (DecodeMap e)
