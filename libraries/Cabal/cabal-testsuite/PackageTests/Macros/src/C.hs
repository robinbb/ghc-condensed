{-# LANGUAGE CPP #-}
module C where
#ifdef VERSION_directory
#error "Should not see macro from executable macros-a"
#endif
#ifdef VERSION_containers
#error "Should not see macro from executable macros-b"
#endif
import Prelude  -- prelude-imports: no dump; list the names by hand
import System.FilePath ()

c :: String
c = CURRENT_COMPONENT_ID
