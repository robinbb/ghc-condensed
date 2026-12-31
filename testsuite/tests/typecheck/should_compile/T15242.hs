{-# OPTIONS_GHC -ddump-tc-ast #-}

module T15242 where

import Prelude

f = (((const) 3)) ((((seq) 'a')) 'b')
g = ((((((((((id id)) id) id) id))) id))) id
