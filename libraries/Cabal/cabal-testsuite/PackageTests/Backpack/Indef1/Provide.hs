{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module Provide where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Map
newtype MyMap a = MyMap (Map String a)
    deriving (Functor)
