module OverD where
-- Tests that we verify consistency of type families between
-- transitive imports.
import Prelude  -- prelude-imports: no dump; list the names by hand

import OverB
import OverC
