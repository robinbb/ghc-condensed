module BootFldReexport where

import Prelude  -- prelude-imports: no dump; list the names by hand

import {-# SOURCE #-} BootFldReexport_N
  ( fld {- variable -} )
import BootFldReexport_O
  ( fld {- record field -} )

test3 = fld
