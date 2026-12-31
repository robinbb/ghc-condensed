module AssocTyDef01 where

import Prelude

class Cls a where
    type Typ a

instance Cls Int where
    -- No default: an error
