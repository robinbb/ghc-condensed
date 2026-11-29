{-# LANGUAGE Haskell2010 #-}

-- Haddock comments are parsed as separate declarations so we
-- need to insert a ';' when using them with explicit layout.
-- This should probably be changed.

module NoLayout where {
  import Prelude (Int, undefined);
  -- | the function 'g'
  ;
  g :: Int;
  g = undefined
 }

