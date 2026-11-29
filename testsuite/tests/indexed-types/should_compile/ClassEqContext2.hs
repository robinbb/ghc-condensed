{-# LANGUAGE TypeFamilies #-}

module ClassEqContext  where 

import Text.Show (Show)
import Prelude (type (~))

class (Show a,a ~ b) => C a b
