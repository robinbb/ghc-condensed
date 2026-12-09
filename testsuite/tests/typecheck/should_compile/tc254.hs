{-# LANGUAGE TypeFamilies #-}
module AssocTyDef01 where

import Data.Int (Int)

class Cls a where
    type Typ a

instance Cls Int where
    -- No default: an error
