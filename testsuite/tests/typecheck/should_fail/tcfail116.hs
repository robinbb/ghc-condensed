{-# LANGUAGE Haskell2010 #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- in Haskell 98, methods must mention the class variable
-- (SourceForge bug #756454).
class Foo a where
    bug :: ()
