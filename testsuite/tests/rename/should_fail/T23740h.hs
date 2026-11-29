{-# LANGUAGE RequiredTypeArguments #-}

module T23740h where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
    f :: a -> Bool

instance C (Maybe id) where
    f (Just _) = True
    f Nothing = False