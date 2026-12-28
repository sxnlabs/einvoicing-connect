# frozen_string_literal: true

source "https://rubygems.org"

gemspec

# parallel 2.x requires Ruby >= 3.3, this gem supports >= 3.2 (gemspec + CI).
# Pulled in transitively by rubocop.
gem "parallel", "< 2.0", group: :development

# hexapdf 1.13 rewrites the XMP of a PDF 2.0 document, which drops the PDF/A-3 and Factur-X
# identification einvoicing 0.12 writes. To lift once einvoicing ships its fix (its PR 38).
gem "hexapdf", "~> 1.12.0", group: %i[development test]
