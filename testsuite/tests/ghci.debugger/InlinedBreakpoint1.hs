module InlinedBreakpoint1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- proof that optimization is enabled
rul :: String
rul = "unoptimized"
{-# noinline rul #-}
{-# rules "rul" rul = "optimized" #-}

inl :: IO ()
inl = putStrLn "interpretation"
{-# inline inl #-}
