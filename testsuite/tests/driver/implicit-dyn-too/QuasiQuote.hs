{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell, QuasiQuotes #-}

-- example taken from the GHC documentation
module QuasiQuote where

import Prelude (fromInteger)

import Prelude (Integer)

import QuasiExpr

val :: Integer
val = eval [expr|1 + 2|]
