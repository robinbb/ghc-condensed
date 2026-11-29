{-# LANGUAGE TypeAbstractions #-}
{-# LANGUAGE TypeApplications #-}

module TyAppPat_TooMany where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Maybe Int -> Int
f (Just @Int @Bool x) = x
f Nothing = 10
