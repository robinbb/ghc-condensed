{-# LANGUAGE Haskell2010 #-}

-- #2994

module T2994 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class MonadReader a b 

newtype Reader' r a = Reader' (r -> a)

instance MonadReader Int

instance MonadReader (Reader' r)

instance MonadReader r r (Reader' r)
