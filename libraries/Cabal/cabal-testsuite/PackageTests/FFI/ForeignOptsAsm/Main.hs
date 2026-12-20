{-# LANGUAGE ForeignFunctionInterface #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand
import Foreign.C (CInt (..))

foreign import ccall "asmlib.h meaning_of_life_asm"
  meaning_of_life_asm :: IO CInt

main :: IO ()
main = do
    secret <- meaning_of_life_asm
    -- The value 33 comes from meaning_of_life_val - see asm-options in the cabal file.
    if secret == 33
        then putStrLn ("The secret is " ++ show secret)
        else error ("Expected value 33, got " ++ show secret)
