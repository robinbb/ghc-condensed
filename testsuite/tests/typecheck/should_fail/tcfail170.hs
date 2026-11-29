{-# LANGUAGE FunctionalDependencies #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a b | a -> b

instance C [p] [q]
        -- Coverage condition fails
