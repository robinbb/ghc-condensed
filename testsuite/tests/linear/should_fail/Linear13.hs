{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE UnicodeSyntax #-}
module Linear13 where

import Prelude  -- prelude-imports: no dump; list the names by hand

incorrectLet :: a ⊸ ()
incorrectLet a = let _x = a in ()

incorrectLetWithSignature :: (Bool->Bool) %1 -> ()
incorrectLetWithSignature x = let _y :: Bool->Bool; _y = x in ()

incorrectLazyMatch :: (a,b) ⊸ b
incorrectLazyMatch x = let (_a,b) = x in b

incorrectCasePromotion :: (a,b) ⊸ b
incorrectCasePromotion x = case x of (_a,b) -> b
