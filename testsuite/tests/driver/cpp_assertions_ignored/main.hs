{-# LANGUAGE CPP #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Control.Exception (assert)

main = 
    if assertsEnabled 
    then putStrLn "Assertions Enabled" 
    else putStrLn "Assertions Ignored"

assertsEnabled :: Bool
#ifdef __GLASGOW_HASKELL_ASSERTS_IGNORED__
assertsEnabled = False
#else
assertsEnabled = True
#endif
