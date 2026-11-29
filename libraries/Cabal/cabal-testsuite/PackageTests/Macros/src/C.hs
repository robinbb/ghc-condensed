{-# LANGUAGE CPP #-}
module C where
import Prelude  -- prelude-imports: no dump; list the names by hand
#ifdef VERSION_directory
#error "Should not see macro from executable macros-a"
#endif
#ifdef VERSION_containers
#error "Should not see macro from executable macros-b"
#endif
c :: String
c = CURRENT_COMPONENT_ID
