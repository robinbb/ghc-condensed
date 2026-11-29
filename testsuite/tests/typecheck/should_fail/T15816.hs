{-# Language TypeApplications #-}
{-# Language TypeFamilies        #-}

module T15816 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

data family U
data instance U @Int
