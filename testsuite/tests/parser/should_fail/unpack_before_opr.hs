{-# LANGUAGE TypeOperators #-}

module UnpackBeforeOperator where

import Prelude  -- prelude-imports: no dump; list the names by hand

data a + b
data T = T { t :: {-# UNPACK #-} + Int }
