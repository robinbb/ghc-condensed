{-# LANGUAGE TypeOperators #-}

module T6027 where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Int (Int)
import Data.String (String)

data (?) a b = Q a b

infixr 2 ?

test :: Int ? String ? Bool
test = 0 `Q` ("foo" `Q` True)
