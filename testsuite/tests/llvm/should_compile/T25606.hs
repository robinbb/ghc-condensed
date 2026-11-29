{-# LANGUAGE CPP #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
main :: IO ()
main = do
#if defined(__GLASGOW_HASKELL_LLVM__)
  putStrLn $ "__GLASGOW_HASKELL_LLVM__ = " ++ show __GLASGOW_HASKELL_LLVM__
#else
#error __GLASGOW_HASKELL_LLVM__ is not defined
#endif
