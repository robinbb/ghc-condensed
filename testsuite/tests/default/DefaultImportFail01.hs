-- | Import a module with an unexported @default Monoid@ declaration

import Prelude
import NonExportMonoidSum ()

main = print mempty
