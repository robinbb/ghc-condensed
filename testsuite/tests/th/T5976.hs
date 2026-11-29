{-# LANGUAGE TemplateHaskell #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
$( error ("foo " ++ error "bar") )
