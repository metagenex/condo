{
    "$schema": "https://json-schema.org/draft/2020-12/schema",
    "$id": "https://raw.githubusercontent.com/dgs-avs/geilesiech//nextflow_schema.json",
    "title": "dgs-avs/geilesiech pipeline parameters",
    "description": "ASV Alignment Workflow",
    "type": "object",
    "$defs": {
        "input_output_options": {
            "title": "Input/output options",
            "type": "object",
            "fa_icon": "fas fa-terminal",
            "description": "Define where the pipeline should find input data and save output data.",
            "properties": {
                "indir": {
                    "type": "string",
                    "description": "Select the directory where your data is located",
                    "format": "directory-path"
                },
                "outdir": {
                    "type": "string",
                    "format": "directory-path",
                    "description": "The output directory where the results will be saved. You have to use absolute paths to storage on Cloud infrastructure.",
                    "fa_icon": "fas fa-folder-open"
                }
            },
            "required": [
                "indir"
            ]
        },
        "quality_control_parameters": {
            "title": "Quality Control Parameters",
            "type": "object",
            "description": "Parameters for filtering data",
            "default": "",
            "properties": {
                "minqval": {
                    "type": "integer",
                    "default": 20,
                    "description": "Minimum p-value / Phred Score threshold",
                    "minimum": 10,
                    "maximum": 100
                },
                "minreadlen": {
                    "type": "integer",
                    "default": 250,
                    "description": "Minimum read length",
                    "minimum": 100,
                    "maximum": 1000000
                },
                "maxreadlen": {
                    "type": "integer",
                    "default": 30000,
                    "description": "Maximum read length",
                    "minimum": 150,
                    "maximum": 100000
                }
            }
        },
        "reference": {
            "title": "Reference",
            "type": "object",
            "description": "Set which reference database to use and minimal parameters for a match",
            "default": "",
            "properties": {
                "referencepath": {
                    "type": "string",
                    "description": "Path to the reference you with to align your data against",
                    "pattern": ".fasta$",
                    "format": "file-path"
                },
                "minpident": {
                    "type": "integer",
                    "description": "Minimum percent identity threshold for a hit to be considered",
                    "default": 98,
                    "minimum": 80,
                    "maximum": 100
                },
                "minquerycov": {
                    "type": "integer",
                    "default": 80
                }
            }
        }
    },
    "allOf": [
        {
            "$ref": "#/$defs/input_output_options"
        },
        {
            "$ref": "#/$defs/quality_control_parameters"
        },
        {
            "$ref": "#/$defs/reference"
        }
    ]
}