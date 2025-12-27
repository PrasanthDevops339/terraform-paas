#!/usr/bin/env python3
"""
Terraform PaaS Orchestrator
This script processes YAML configuration files and generates Terraform code
using Jinja2 templates to deploy AWS infrastructure.
"""

import os
import sys
import yaml
import argparse
import subprocess
from pathlib import Path
from jinja2 import Environment, FileSystemLoader, TemplateNotFound
from typing import Dict, Any, Optional
import json
import logging

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


class TerraformPaaSOrchestrator:
    """Main orchestrator class for the Terraform PaaS platform."""
    
    def __init__(self, config_file: str, output_dir: Optional[str] = None):
        """
        Initialize the orchestrator.
        
        Args:
            config_file: Path to the YAML configuration file
            output_dir: Directory where Terraform files will be generated
        """
        self.config_file = Path(config_file)
        self.base_dir = Path(__file__).parent.parent
        self.templates_dir = self.base_dir / "templates"
        
        # Set output directory
        if output_dir:
            self.output_dir = Path(output_dir)
        else:
            # Default to deployments/<deployment-name>
            self.output_dir = None  # Will be set after loading config
        
        self.config = {}
        self.jinja_env = Environment(
            loader=FileSystemLoader(str(self.templates_dir)),
            trim_blocks=True,
            lstrip_blocks=True
        )
        
    def load_config(self) -> Dict[str, Any]:
        """Load and validate the YAML configuration file."""
        logger.info(f"Loading configuration from {self.config_file}")
        
        if not self.config_file.exists():
            raise FileNotFoundError(f"Configuration file not found: {self.config_file}")
        
        with open(self.config_file, 'r') as f:
            self.config = yaml.safe_load(f)
        
        # Validate required fields
        if 'deployment' not in self.config:
            raise ValueError("Configuration must contain 'deployment' section")
        
        required_deployment_fields = ['name', 'environment', 'service_type']
        for field in required_deployment_fields:
            if field not in self.config['deployment']:
                raise ValueError(f"deployment.{field} is required")
        
        # Set default output directory if not provided
        if not self.output_dir:
            deployment_name = self.config['deployment']['name']
            self.output_dir = self.base_dir / "deployments" / deployment_name
        
        logger.info(f"Configuration loaded successfully for {self.config['deployment']['name']}")
        return self.config
    
    def validate_service_type(self) -> None:
        """Validate that the service type is supported."""
        service_type = self.config['deployment']['service_type']
        supported_types = ['ecs-fargate', 'lambda', 'rds']
        
        if service_type not in supported_types:
            raise ValueError(
                f"Unsupported service type: {service_type}. "
                f"Supported types: {', '.join(supported_types)}"
            )
    
    def create_output_directory(self) -> None:
        """Create the output directory for Terraform files."""
        logger.info(f"Creating output directory: {self.output_dir}")
        self.output_dir.mkdir(parents=True, exist_ok=True)
    
    def render_template(self, template_name: str, context: Dict[str, Any]) -> str:
        """
        Render a Jinja2 template with the given context.
        
        Args:
            template_name: Name of the template file
            context: Dictionary containing template variables
            
        Returns:
            Rendered template as string
        """
        try:
            template = self.jinja_env.get_template(template_name)
            return template.render(**context)
        except TemplateNotFound:
            raise FileNotFoundError(f"Template not found: {template_name}")
    
    def generate_terraform_files(self) -> None:
        """Generate Terraform files from templates based on service type."""
        logger.info("Generating Terraform files...")
        
        service_type = self.config['deployment']['service_type']
        
        # Generate backend configuration (common to all)
        backend_content = self.render_template('backend.tf.j2', self.config)
        backend_file = self.output_dir / 'backend.tf'
        with open(backend_file, 'w') as f:
            f.write(backend_content)
        logger.info(f"Generated: {backend_file}")
        
        # Generate service-specific main.tf
        if service_type == 'ecs-fargate':
            main_template = 'ecs-fargate-main.tf.j2'
        elif service_type == 'lambda':
            main_template = 'lambda-main.tf.j2'
        elif service_type == 'rds':
            main_template = 'rds-main.tf.j2'
        
        main_content = self.render_template(main_template, self.config)
        main_file = self.output_dir / 'main.tf'
        with open(main_file, 'w') as f:
            f.write(main_content)
        logger.info(f"Generated: {main_file}")
        
        # Generate outputs.tf
        outputs_content = self.render_template('outputs.tf.j2', self.config)
        outputs_file = self.output_dir / 'outputs.tf'
        with open(outputs_file, 'w') as f:
            f.write(outputs_content)
        logger.info(f"Generated: {outputs_file}")
        
        # Copy original config for reference
        config_backup = self.output_dir / 'config.yaml'
        with open(config_backup, 'w') as f:
            yaml.dump(self.config, f, default_flow_style=False)
        logger.info(f"Saved configuration backup: {config_backup}")
    
    def terraform_init(self) -> bool:
        """Run terraform init in the output directory."""
        logger.info("Running terraform init...")
        try:
            result = subprocess.run(
                ['terraform', 'init'],
                cwd=self.output_dir,
                capture_output=True,
                text=True,
                check=True
            )
            logger.info("Terraform init completed successfully")
            logger.debug(result.stdout)
            return True
        except subprocess.CalledProcessError as e:
            logger.error(f"Terraform init failed: {e.stderr}")
            return False
        except FileNotFoundError:
            logger.error("Terraform not found. Please install Terraform.")
            return False
    
    def terraform_plan(self) -> bool:
        """Run terraform plan in the output directory."""
        logger.info("Running terraform plan...")
        try:
            result = subprocess.run(
                ['terraform', 'plan', '-out=tfplan'],
                cwd=self.output_dir,
                capture_output=True,
                text=True,
                check=True
            )
            logger.info("Terraform plan completed successfully")
            print(result.stdout)
            return True
        except subprocess.CalledProcessError as e:
            logger.error(f"Terraform plan failed: {e.stderr}")
            print(e.stdout)
            return False
    
    def terraform_apply(self, auto_approve: bool = False) -> bool:
        """Run terraform apply in the output directory."""
        logger.info("Running terraform apply...")
        
        cmd = ['terraform', 'apply']
        if auto_approve:
            cmd.append('-auto-approve')
        else:
            cmd.append('tfplan')
        
        try:
            result = subprocess.run(
                cmd,
                cwd=self.output_dir,
                capture_output=True,
                text=True,
                check=True
            )
            logger.info("Terraform apply completed successfully")
            print(result.stdout)
            return True
        except subprocess.CalledProcessError as e:
            logger.error(f"Terraform apply failed: {e.stderr}")
            print(e.stdout)
            return False
    
    def terraform_destroy(self, auto_approve: bool = False) -> bool:
        """Run terraform destroy in the output directory."""
        logger.info("Running terraform destroy...")
        
        cmd = ['terraform', 'destroy']
        if auto_approve:
            cmd.append('-auto-approve')
        
        try:
            result = subprocess.run(
                cmd,
                cwd=self.output_dir,
                capture_output=True,
                text=True,
                check=True
            )
            logger.info("Terraform destroy completed successfully")
            print(result.stdout)
            return True
        except subprocess.CalledProcessError as e:
            logger.error(f"Terraform destroy failed: {e.stderr}")
            print(e.stdout)
            return False
    
    def run(self, action: str = 'plan', auto_approve: bool = False) -> bool:
        """
        Run the full orchestration pipeline.
        
        Args:
            action: Terraform action to perform (plan, apply, destroy)
            auto_approve: Whether to auto-approve apply/destroy
            
        Returns:
            True if successful, False otherwise
        """
        try:
            # Load and validate configuration
            self.load_config()
            self.validate_service_type()
            
            # Create output directory
            self.create_output_directory()
            
            # Generate Terraform files
            self.generate_terraform_files()
            
            # Initialize Terraform
            if not self.terraform_init():
                return False
            
            # Perform requested action
            if action == 'plan':
                return self.terraform_plan()
            elif action == 'apply':
                if not self.terraform_plan():
                    return False
                return self.terraform_apply(auto_approve)
            elif action == 'destroy':
                return self.terraform_destroy(auto_approve)
            elif action == 'generate':
                logger.info("Terraform files generated successfully. Run terraform commands manually.")
                return True
            else:
                logger.error(f"Unknown action: {action}")
                return False
                
        except Exception as e:
            logger.error(f"Error during orchestration: {str(e)}")
            return False


def main():
    """Main entry point for the CLI."""
    parser = argparse.ArgumentParser(
        description='Terraform PaaS Orchestrator - Deploy AWS infrastructure from YAML configs',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # Generate Terraform files only
  %(prog)s -c examples/ecs-fargate-app.yaml -a generate
  
  # Run terraform plan
  %(prog)s -c examples/lambda-app.yaml -a plan
  
  # Apply changes (will prompt for confirmation)
  %(prog)s -c examples/rds-database.yaml -a apply
  
  # Apply with auto-approval
  %(prog)s -c config/my-app.yaml -a apply --auto-approve
  
  # Destroy infrastructure
  %(prog)s -c config/my-app.yaml -a destroy --auto-approve
        """
    )
    
    parser.add_argument(
        '-c', '--config',
        required=True,
        help='Path to the YAML configuration file'
    )
    
    parser.add_argument(
        '-o', '--output-dir',
        help='Output directory for generated Terraform files (default: deployments/<deployment-name>)'
    )
    
    parser.add_argument(
        '-a', '--action',
        choices=['generate', 'plan', 'apply', 'destroy'],
        default='plan',
        help='Action to perform (default: plan)'
    )
    
    parser.add_argument(
        '--auto-approve',
        action='store_true',
        help='Skip interactive approval for apply/destroy'
    )
    
    parser.add_argument(
        '-v', '--verbose',
        action='store_true',
        help='Enable verbose logging'
    )
    
    args = parser.parse_args()
    
    if args.verbose:
        logger.setLevel(logging.DEBUG)
    
    # Create orchestrator and run
    orchestrator = TerraformPaaSOrchestrator(
        config_file=args.config,
        output_dir=args.output_dir
    )
    
    success = orchestrator.run(
        action=args.action,
        auto_approve=args.auto_approve
    )
    
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
