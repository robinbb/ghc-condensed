{-# OPTIONS_GHC -ddump-tc-ast #-}

module T15242 where

import Prelude (fromInteger)

import Data.Function (const, id)
import Prelude (seq)

f = (((const) 3)) ((((seq) 'a')) 'b')
g = ((((((((((id id)) id) id) id))) id))) id
