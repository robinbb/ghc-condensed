-- | Import a module that implicitly exports a @default Monoid@

import Prelude
import ExportImplicitMonoidProduct ()
import ReExportShowSumModule ()

main = print mempty
