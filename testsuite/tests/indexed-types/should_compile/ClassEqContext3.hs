{-# LANGUAGE TypeFamilies #-}

module ClassEqContext  where 

import Data.Char (Char)
import Prelude (type (~))

class a ~ b => C a b

instance C Char Char
