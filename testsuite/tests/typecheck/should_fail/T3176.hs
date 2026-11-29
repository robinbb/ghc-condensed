{-# LANGUAGE ExistentialQuantification #-}

-- #3176

module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

data ES = forall a. Show a => ES {unES:: a}

smallPrintES f t = show $ unES $ f t 
