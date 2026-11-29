{-# LANGUAGE Haskell2010 #-}

-- Test #3265

module T3265 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data a :+: b = Left a | Right b

class a :*: b where {}
