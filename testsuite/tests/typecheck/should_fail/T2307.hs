{-# LANGUAGE FunctionalDependencies,
              UndecidableInstances #-}

-- #2307

module ShouldFail where

 import Prelude  -- prelude-imports: no dump; list the names by hand

 class C a b c | a -> b, a -> c
 instance C Int (Maybe String) Float
 instance C Int (Maybe Bool)   Double
