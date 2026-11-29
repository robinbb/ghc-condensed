{-# LANGUAGE TypeFamilies #-}
module Foo where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Typeable (Proxy(..), typeRep)

data family T a
data instance T Int = MkT

main :: IO ()
main = print $ typeRep (Proxy :: Proxy MkT)
