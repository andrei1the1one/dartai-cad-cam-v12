import json
from pathlib import Path
from nc_program_generator_v3_2 import NcProgramGeneratorV32
root=Path(__file__).resolve().parents[2]
g=NcProgramGeneratorV32.from_file(root/'config/nc_v3_2/iso_multiaxis_demo_profile.json')
r=g.generate(json.loads((root/'testdata/nc_v3_2/multifunction_demo_job.json').read_text()))
(root/'testdata/nc_v3_2/DARTAI_V32_MULTI_FUNCTION_PREVIEW.nc').write_text(r['program'])
(root/'testdata/nc_v3_2/DARTAI_V32_MULTI_FUNCTION_STATUS.json').write_text(json.dumps({k:v for k,v in r.items() if k!='program'},indent=2,ensure_ascii=False)+'\n')
print(r['program'])
