{-# LANGUAGE ForeignFunctionInterface #-}
module SymbolsViaSections where
import Prelude  -- prelude-imports: no dump; list the names by hand
foreign export ccall test :: Int -> IO ()
test :: Int -> IO ()
test i = putStrLn (replicate i '.')
